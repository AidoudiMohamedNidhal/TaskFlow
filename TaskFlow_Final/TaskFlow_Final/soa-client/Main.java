import generated.taskflow.PlanificationTache;
import generated.taskflow.PlanificationTacheService;
import java.time.LocalDate;

public class Main {
    public static void main(String[] args) {
        PlanificationTacheService service = new PlanificationTacheService();
        PlanificationTache port = service.getPlanificationTachePort();
        String date = LocalDate.now().plusDays(2).toString();
        System.out.println("Jours restants : " + port.joursRestants(date));
        System.out.println("Urgence : " + port.niveauUrgence("HIGH", date));
        System.out.println("Progression : " + port.calculerProgression(3, 2) + " %");
    }
}
