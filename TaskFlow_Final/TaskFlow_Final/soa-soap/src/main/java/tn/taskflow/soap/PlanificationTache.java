package tn.taskflow.soap;
import javax.jws.*;
import javax.xml.ws.WebServiceException;
import java.time.*;
import java.time.temporal.ChronoUnit;

@WebService(name="PlanificationTache",serviceName="PlanificationTacheService",portName="PlanificationTachePort",targetNamespace="https://taskflow.tn/soap")
public class PlanificationTache {
 @WebMethod public long joursRestants(@WebParam(name="dateEcheance") String date){return ChronoUnit.DAYS.between(LocalDate.now(),parse(date));}
 @WebMethod public String niveauUrgence(@WebParam(name="priorite") String priority,@WebParam(name="dateEcheance") String date){
  if(priority==null||!java.util.Arrays.asList("HIGH","MEDIUM","LOW").contains(priority))throw new WebServiceException("Priorité attendue: HIGH, MEDIUM ou LOW");
  long days=joursRestants(date);
  if(days<0)return "En retard : "+(-days)+" jour(s)";
  if(days==0)return "Urgent : échéance aujourd'hui";
  if(days<=2||priority.equals("HIGH"))return "Urgent : il reste "+days+" jour(s)";
  if(days<=7)return "À planifier : il reste "+days+" jour(s)";
  return "Planifié : il reste "+days+" jour(s)";
 }
 @WebMethod public int calculerProgression(@WebParam(name="totalSousTaches") int total,@WebParam(name="sousTachesTerminees") int done){
  if(total<0||done<0||done>total)throw new WebServiceException("Valeurs invalides: 0 <= terminées <= total");return total==0?0:(int)Math.round(100.0*done/total);
 }
 private LocalDate parse(String date){try{return LocalDate.parse(date);}catch(Exception e){throw new WebServiceException("Date invalide: format AAAA-MM-JJ attendu");}}
}
