package tn.taskflow.soap;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import java.time.LocalDate;
class PlanningTest {
 private final PlanificationTache service=new PlanificationTache();
 @Test void dateBoundaries(){assertEquals(0,service.joursRestants(LocalDate.now().toString()));assertEquals(-1,service.joursRestants(LocalDate.now().minusDays(1).toString()));assertTrue(service.niveauUrgence("LOW",LocalDate.now().minusDays(1).toString()).startsWith("En retard"));assertTrue(service.niveauUrgence("HIGH",LocalDate.now().plusDays(15).toString()).startsWith("Urgent"));}
 @Test void progressAndInvalidValues(){assertEquals(0,service.calculerProgression(0,0));assertEquals(67,service.calculerProgression(3,2));assertEquals(100,service.calculerProgression(2,2));assertThrows(Exception.class,()->service.calculerProgression(2,3));assertThrows(Exception.class,()->service.joursRestants("2026-02-30"));assertThrows(Exception.class,()->service.niveauUrgence("UNKNOWN",LocalDate.now().toString()));}
}
