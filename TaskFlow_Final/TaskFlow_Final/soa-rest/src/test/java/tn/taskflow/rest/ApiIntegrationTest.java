package tn.taskflow.rest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.assertj.core.api.Assertions.*;

@SpringBootTest(properties={"spring.datasource.url=jdbc:h2:mem:test;DB_CLOSE_DELAY=-1"}) @AutoConfigureMockMvc
class ApiIntegrationTest {
 @Autowired MockMvc mvc; @Autowired ObjectMapper json;
 String register(String email)throws Exception{return json.readTree(mvc.perform(post("/auth/register").contentType("application/json").content(json.writeValueAsString(Map.of("name","Test","email",email,"password","TestPassword123")))).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString()).get("token").asText();}
 @Test void realWorkflowAndUserIsolation() throws Exception {
  String a="Bearer "+register("a@example.org"), b="Bearer "+register("b@example.org");
  mvc.perform(get("/taches")).andExpect(status().isUnauthorized());
  String body="{\"title\":\"Soutenance\",\"description\":\"Préparer\",\"priority\":\"HIGH\",\"dueDate\":\"2030-01-01\"}";
  String id=json.readTree(mvc.perform(post("/taches").header("Authorization",a).contentType("application/json").content(body)).andExpect(status().isCreated()).andExpect(header().exists("Location")).andReturn().getResponse().getContentAsString()).get("id").asText();
  mvc.perform(get("/taches/"+id).header("Authorization",b)).andExpect(status().isNotFound());
  mvc.perform(delete("/taches/"+id).header("Authorization",b)).andExpect(status().isNotFound());
  mvc.perform(patch("/taches/"+id).header("Authorization",b).contentType("application/json").content("{\"completed\":true}")).andExpect(status().isNotFound());
  mvc.perform(post("/taches/"+id+"/sous-taches").header("Authorization",a).contentType("application/json").content("{\"title\":\"Tester SOAP\"}")).andExpect(status().isCreated()).andExpect(jsonPath("$.subtasks.length()").value(1));
  mvc.perform(put("/taches/"+id).header("Authorization",a).contentType("application/json").content(body.replace("HIGH","MEDIUM"))).andExpect(status().isOk()).andExpect(jsonPath("$.priority").value("MEDIUM"));
  mvc.perform(patch("/taches/"+id).header("Authorization",a).contentType("application/json").content("{\"completed\":true}")).andExpect(status().isOk());
  mvc.perform(get("/dashboard").header("Authorization",a)).andExpect(jsonPath("$.progress").value(100));
  mvc.perform(get("/dashboard").header("Authorization",b)).andExpect(jsonPath("$.total").value(0));
  mvc.perform(delete("/taches/"+id).header("Authorization",a)).andExpect(status().isNoContent());
  mvc.perform(post("/auth/logout").header("Authorization",a)).andExpect(status().isNoContent());
  mvc.perform(get("/taches").header("Authorization",a)).andExpect(status().isUnauthorized());
 }
 @Test void invalidInputsAndDuplicateEmails()throws Exception{
  String token="Bearer "+register("duplicate@example.org");
  mvc.perform(post("/auth/register").contentType("application/json").content("{\"name\":\"Test\",\"email\":\"duplicate@example.org\",\"password\":\"TestPassword123\"}")).andExpect(status().isConflict());
  mvc.perform(post("/auth/login").contentType("application/json").content("{\"email\":\"duplicate@example.org\",\"password\":\"incorrect\"}")).andExpect(status().isUnauthorized());
  mvc.perform(post("/taches").header("Authorization",token).contentType("application/json").content("{\"title\":\"\",\"description\":\"\",\"priority\":\"INVALID\",\"dueDate\":\"2030-01-01\"}")).andExpect(status().isBadRequest());
  mvc.perform(get("/taches").header("Authorization",token).param("statut","INVALID")).andExpect(status().isBadRequest());
  mvc.perform(post("/auth/register").contentType("application/json").content(json.writeValueAsString(Map.of("name","UTF8","email","utf8@example.org","password","é".repeat(40))))).andExpect(status().isBadRequest());
 }
 @Test void openApiAndHealthAreAvailable()throws Exception{
  mvc.perform(get("/health")).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UP"));
  mvc.perform(get("/v3/api-docs")).andExpect(status().isOk()).andExpect(jsonPath("$.paths['/taches']").exists()).andExpect(jsonPath("$.components.securitySchemes.bearerAuth.scheme").value("bearer"));
 }
}
