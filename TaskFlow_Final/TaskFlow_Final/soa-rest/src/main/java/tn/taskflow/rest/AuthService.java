package tn.taskflow.rest;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.*;

@Service
public class AuthService {
 private final JdbcTemplate db;
 private final BCryptPasswordEncoder encoder=new BCryptPasswordEncoder();
 public AuthService(JdbcTemplate db){this.db=db;}
 public Map<String,Object> register(String name,String email,String password){
  validatePasswordBytes(password);
  String id=UUID.randomUUID().toString();
  try {db.update("INSERT INTO users VALUES (?,?,?,?)",id,name.trim(),email.trim().toLowerCase(Locale.ROOT),encoder.encode(password));}
  catch(org.springframework.dao.DuplicateKeyException ex){throw new ResponseStatusException(CONFLICT,"Cet email est déjà utilisé");}
  return issue(id);
 }
 public Map<String,Object> login(String email,String password){
  validatePasswordBytes(password);
  var rows=db.queryForList("SELECT * FROM users WHERE email=?",email.trim().toLowerCase(Locale.ROOT));
  if(rows.isEmpty()||!encoder.matches(password,(String)rows.get(0).get("PASSWORD"))) throw new ResponseStatusException(UNAUTHORIZED,"Identifiants incorrects");
  return issue((String)rows.get(0).get("ID"));
 }
 private Map<String,Object> issue(String id){
  byte[] bytes=new byte[32]; new SecureRandom().nextBytes(bytes);
  String token=Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
  db.update("DELETE FROM sessions WHERE expires_at<?",Instant.now().getEpochSecond());
  db.update("INSERT INTO sessions VALUES (?,?,?)",hash(token),id,Instant.now().plusSeconds(86400).getEpochSecond());
  var user=db.queryForMap("SELECT id,name,email FROM users WHERE id=?",id);
  return Map.of("token",token,"user",Map.of("id",user.get("ID"),"name",user.get("NAME"),"email",user.get("EMAIL")));
 }
 public String require(String header){
  if(header==null||!header.startsWith("Bearer "))throw new ResponseStatusException(UNAUTHORIZED,"Connexion requise");
  var ids=db.queryForList("SELECT user_id FROM sessions WHERE token_hash=? AND expires_at>?",String.class,hash(header.substring(7)),Instant.now().getEpochSecond());
  if(ids.isEmpty())throw new ResponseStatusException(UNAUTHORIZED,"Session expirée");return ids.get(0);
 }
 public void logout(String header){require(header);db.update("DELETE FROM sessions WHERE token_hash=?",hash(header.substring(7)));}
 private String hash(String token){try{return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8)));}catch(Exception ex){throw new IllegalStateException(ex);}}
 private void validatePasswordBytes(String password){
  if(password.getBytes(StandardCharsets.UTF_8).length>72)throw new ResponseStatusException(BAD_REQUEST,"Le mot de passe dépasse 72 octets UTF-8. Utilisez un mot de passe plus court.");
 }
}
