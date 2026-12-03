package tn.taskflow.rest;
import java.time.LocalDate;
import java.net.URI;
import java.util.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;

@RestController @SecurityRequirement(name="bearerAuth")
public class TaskController {
 private final AuthService auth;private final TaskService service;
 public TaskController(AuthService auth,TaskService service){this.auth=auth;this.service=service;}
 public record TaskInput(@NotBlank @Size(max=160) String title,@NotNull @Size(max=4000) String description,@NotNull @Pattern(regexp="LOW|MEDIUM|HIGH") String priority,@NotNull LocalDate dueDate,String categoryId){}
 public record Completion(@NotNull Boolean completed){}
 public record Label(@NotBlank @Size(max=80) String name){}
 public record Subtask(@NotBlank @Size(max=160) String title){}
 @GetMapping("/taches") public Object list(@RequestHeader(value="Authorization",required=false) String h,@RequestParam(required=false) String q,@RequestParam(required=false) String statut,@RequestParam(required=false) String priorite,@RequestParam(required=false) String categorie){return service.tasks(auth.require(h),q,statut,priorite,categorie);}
 @GetMapping("/taches/{id}") public Object get(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id){return service.get(auth.require(h),id);}
 @PostMapping("/taches") public ResponseEntity<?> create(@RequestHeader(value="Authorization",required=false) String h,@Valid @RequestBody TaskInput r){var t=service.create(auth.require(h),r);return ResponseEntity.created(URI.create("/taches/"+t.get("id"))).body(t);}
 @PutMapping("/taches/{id}") public Object update(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@Valid @RequestBody TaskInput r){return service.update(auth.require(h),id,r);}
 @PatchMapping("/taches/{id}") public Object complete(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@Valid @RequestBody Completion r){return service.complete(auth.require(h),id,r.completed());}
 @DeleteMapping("/taches/{id}") @ResponseStatus(HttpStatus.NO_CONTENT) public void delete(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id){service.delete(auth.require(h),id);}
 @GetMapping("/dashboard") public Object dashboard(@RequestHeader(value="Authorization",required=false) String h){return service.dashboard(auth.require(h));}
 @GetMapping("/categories") public Object categories(@RequestHeader(value="Authorization",required=false) String h){return service.categories(auth.require(h));}
 @PostMapping("/categories") @ResponseStatus(HttpStatus.CREATED) public Object addCategory(@RequestHeader(value="Authorization",required=false) String h,@Valid @RequestBody Label r){return service.addCategory(auth.require(h),r.name());}
 @PutMapping("/categories/{id}") public Object renameCategory(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@Valid @RequestBody Label r){return service.renameCategory(auth.require(h),id,r.name());}
 @DeleteMapping("/categories/{id}") @ResponseStatus(HttpStatus.NO_CONTENT) public void deleteCategory(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id){service.deleteCategory(auth.require(h),id);}
 @PostMapping("/taches/{id}/sous-taches") @ResponseStatus(HttpStatus.CREATED) public Object addSubtask(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@Valid @RequestBody Subtask r){return service.addSubtask(auth.require(h),id,r.title());}
 @PatchMapping("/taches/{id}/sous-taches/{sid}") public Object completeSubtask(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@PathVariable String sid,@Valid @RequestBody Completion r){return service.changeSubtask(auth.require(h),id,sid,r.completed());}
 @DeleteMapping("/taches/{id}/sous-taches/{sid}") @ResponseStatus(HttpStatus.NO_CONTENT) public void deleteSubtask(@RequestHeader(value="Authorization",required=false) String h,@PathVariable String id,@PathVariable String sid){service.deleteSubtask(auth.require(h),id,sid);}
}
