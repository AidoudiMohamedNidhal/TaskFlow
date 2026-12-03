package tn.taskflow.rest;
import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.*;

@Service
public class TaskService {
 private final JdbcTemplate db; public TaskService(JdbcTemplate db){this.db=db;}
 public List<Map<String,Object>> tasks(String user,String q,String status,String priority,String category){
  String selectedStatus=status==null?"":status;
  if(!Set.of("","TODO","DONE","OVERDUE").contains(selectedStatus))throw new ResponseStatusException(BAD_REQUEST,"Statut invalide");
  if(priority!=null&&!priority.isBlank()&&!Set.of("LOW","MEDIUM","HIGH").contains(priority))throw new ResponseStatusException(BAD_REQUEST,"Priorité invalide");
  if(q!=null&&q.length()>160)throw new ResponseStatusException(BAD_REQUEST,"Recherche limitée à 160 caractères");
  var result=new ArrayList<Map<String,Object>>();
  for(var row:db.queryForList("SELECT * FROM tasks WHERE user_id=? ORDER BY due_date,created_at",user)){
   var t=task(row);
   boolean done=Boolean.TRUE.equals(t.get("completed"));
   boolean late=!done&&LocalDate.parse((String)t.get("dueDate")).isBefore(LocalDate.now());
   boolean matchesStatus=selectedStatus.isEmpty()||(selectedStatus.equals("DONE")&&done)||(selectedStatus.equals("TODO")&&!done)||(selectedStatus.equals("OVERDUE")&&late);
   boolean matchesText=q==null||((String)t.get("title")).toLowerCase(Locale.ROOT).contains(q.toLowerCase(Locale.ROOT));
   if(matchesText&&matchesStatus&&(priority==null||priority.isBlank()||priority.equals(t.get("priority")))&&(category==null||category.isBlank()||category.equals(t.get("categoryId"))))result.add(t);
  }
  result.sort(Comparator.<Map<String,Object>>comparingInt(t->(Boolean.TRUE.equals(t.get("completed"))?-100000:score((String)t.get("priority"),(String)t.get("dueDate")))).reversed().thenComparing(t->(String)t.get("dueDate")));
  return result;
 }
 // Transparent rule: overdue +100, today +80, <=2 days +60, <=7 days +30; HIGH +30, MEDIUM +20, LOW +10.
 public int score(String priority,String due){long days=java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(),LocalDate.parse(due));return (days<0?100:days==0?80:days<=2?60:days<=7?30:0)+(priority.equals("HIGH")?30:priority.equals("MEDIUM")?20:10);}
 private Map<String,Object> task(Map<String,Object> row){
  var t=new LinkedHashMap<String,Object>();String id=(String)row.get("ID");
  t.put("id",id);t.put("title",row.get("TITLE"));t.put("description",row.get("DESCRIPTION"));t.put("priority",row.get("PRIORITY"));t.put("dueDate",row.get("DUE_DATE"));t.put("completed",row.get("COMPLETED"));t.put("categoryId",row.get("CATEGORY_ID"));t.put("createdAt",row.get("CREATED_AT"));
  t.put("subtasks",db.queryForList("SELECT * FROM subtasks WHERE task_id=? ORDER BY id",id).stream().map(s->Map.of("id",s.get("ID"),"title",s.get("TITLE"),"completed",s.get("COMPLETED"))).toList());
  t.put("urgencyScore",score((String)row.get("PRIORITY"),(String)row.get("DUE_DATE")));return t;
 }
 public Map<String,Object> get(String user,String id){var rows=db.queryForList("SELECT * FROM tasks WHERE id=? AND user_id=?",id,user);if(rows.isEmpty())throw new ResponseStatusException(NOT_FOUND,"Tâche introuvable");return task(rows.get(0));}
 private void categoryOwned(String user,String id){if(id!=null&&db.queryForObject("SELECT COUNT(*) FROM categories WHERE id=? AND user_id=?",Integer.class,id,user)==0)throw new ResponseStatusException(BAD_REQUEST,"Catégorie invalide");}
 public Map<String,Object> create(String user,TaskController.TaskInput r){categoryOwned(user,r.categoryId());String id=UUID.randomUUID().toString();db.update("INSERT INTO tasks VALUES (?,?,?,?,?,?,?,?,?)",id,user,r.title().trim(),r.description(),r.priority(),r.dueDate().toString(),false,r.categoryId(),Instant.now().toString());return get(user,id);}
 public Map<String,Object> update(String user,String id,TaskController.TaskInput r){get(user,id);categoryOwned(user,r.categoryId());db.update("UPDATE tasks SET title=?,description=?,priority=?,due_date=?,category_id=? WHERE id=? AND user_id=?",r.title().trim(),r.description(),r.priority(),r.dueDate().toString(),r.categoryId(),id,user);return get(user,id);}
 public Map<String,Object> complete(String user,String id,boolean value){get(user,id);db.update("UPDATE tasks SET completed=? WHERE id=? AND user_id=?",value,id,user);return get(user,id);}
 public void delete(String user,String id){get(user,id);db.update("DELETE FROM tasks WHERE id=? AND user_id=?",id,user);}
 public List<Map<String,Object>> categories(String user){return db.queryForList("SELECT id,name FROM categories WHERE user_id=? ORDER BY name",user).stream().map(c->Map.of("id",c.get("ID"),"name",c.get("NAME"))).toList();}
 public Map<String,Object> addCategory(String user,String name){String id=UUID.randomUUID().toString();try{db.update("INSERT INTO categories VALUES (?,?,?)",id,user,name.trim());}catch(org.springframework.dao.DuplicateKeyException ex){throw new ResponseStatusException(CONFLICT,"Catégorie déjà existante");}return Map.of("id",id,"name",name.trim());}
 public Map<String,Object> renameCategory(String user,String id,String name){categoryOwned(user,id);try{db.update("UPDATE categories SET name=? WHERE id=? AND user_id=?",name.trim(),id,user);}catch(org.springframework.dao.DuplicateKeyException ex){throw new ResponseStatusException(CONFLICT,"Catégorie déjà existante");}return Map.of("id",id,"name",name.trim());}
 @Transactional public void deleteCategory(String user,String id){categoryOwned(user,id);db.update("UPDATE tasks SET category_id=NULL WHERE category_id=? AND user_id=?",id,user);db.update("DELETE FROM categories WHERE id=? AND user_id=?",id,user);}
 public Map<String,Object> addSubtask(String user,String id,String title){get(user,id);String sid=UUID.randomUUID().toString();db.update("INSERT INTO subtasks VALUES (?,?,?,?)",sid,id,title.trim(),false);return get(user,id);}
 public Map<String,Object> changeSubtask(String user,String id,String sid,boolean done){get(user,id);if(db.update("UPDATE subtasks SET completed=? WHERE id=? AND task_id=?",done,sid,id)==0)throw new ResponseStatusException(NOT_FOUND,"Sous-tâche introuvable");return get(user,id);}
 public void deleteSubtask(String user,String id,String sid){get(user,id);if(db.update("DELETE FROM subtasks WHERE id=? AND task_id=?",sid,id)==0)throw new ResponseStatusException(NOT_FOUND,"Sous-tâche introuvable");}
 public Map<String,Object> dashboard(String user){var all=tasks(user,null,null,null,null);long done=all.stream().filter(t->Boolean.TRUE.equals(t.get("completed"))).count();long late=all.stream().filter(t->!Boolean.TRUE.equals(t.get("completed"))&&LocalDate.parse((String)t.get("dueDate")).isBefore(LocalDate.now())).count();return Map.of("total",all.size(),"completed",done,"pending",all.size()-done,"overdue",late,"progress",all.isEmpty()?0:Math.round(100.0*done/all.size()));}
}
