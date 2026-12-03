package tn.taskflow.rest;
import java.util.Map;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/auth")
public class AuthController {
 private final AuthService auth; public AuthController(AuthService auth){this.auth=auth;}
 public record Registration(@NotBlank @Size(max=80) String name,@NotBlank @Email @Size(max=254) String email,@NotBlank @Size(min=8,max=64) String password){}
 public record Login(@NotBlank @Email String email,@NotBlank @Size(max=64) String password){}
 @PostMapping("/register") @ResponseStatus(HttpStatus.CREATED) public Map<String,Object> register(@Valid @RequestBody Registration r){return auth.register(r.name(),r.email(),r.password());}
 @PostMapping("/login") public Map<String,Object> login(@Valid @RequestBody Login r){return auth.login(r.email(),r.password());}
 @PostMapping("/logout") @ResponseStatus(HttpStatus.NO_CONTENT) public void logout(@RequestHeader(value="Authorization",required=false) String h){auth.logout(h);}
}
