package tn.taskflow.rest;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.security.SecurityScheme;

@SpringBootApplication
public class TaskFlowApplication {
 public static void main(String[] args) { SpringApplication.run(TaskFlowApplication.class,args); }
 @Bean OpenAPI openApi() {
  return new OpenAPI().info(new Info().title("TaskFlow REST").version("1.0.0"))
    .components(new Components().addSecuritySchemes("bearerAuth",new SecurityScheme().type(SecurityScheme.Type.HTTP).scheme("bearer")));
 }
}
