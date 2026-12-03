
package generated.taskflow;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlType;


/**
 * <p>Classe Java pour calculerProgression complex type.
 * 
 * <p>Le fragment de schéma suivant indique le contenu attendu figurant dans cette classe.
 * 
 * <pre>
 * &lt;complexType name="calculerProgression">
 *   &lt;complexContent>
 *     &lt;restriction base="{http://www.w3.org/2001/XMLSchema}anyType">
 *       &lt;sequence>
 *         &lt;element name="totalSousTaches" type="{http://www.w3.org/2001/XMLSchema}int"/>
 *         &lt;element name="sousTachesTerminees" type="{http://www.w3.org/2001/XMLSchema}int"/>
 *       &lt;/sequence>
 *     &lt;/restriction>
 *   &lt;/complexContent>
 * &lt;/complexType>
 * </pre>
 * 
 * 
 */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "calculerProgression", propOrder = {
    "totalSousTaches",
    "sousTachesTerminees"
})
public class CalculerProgression {

    protected int totalSousTaches;
    protected int sousTachesTerminees;

    /**
     * Obtient la valeur de la propriété totalSousTaches.
     * 
     */
    public int getTotalSousTaches() {
        return totalSousTaches;
    }

    /**
     * Définit la valeur de la propriété totalSousTaches.
     * 
     */
    public void setTotalSousTaches(int value) {
        this.totalSousTaches = value;
    }

    /**
     * Obtient la valeur de la propriété sousTachesTerminees.
     * 
     */
    public int getSousTachesTerminees() {
        return sousTachesTerminees;
    }

    /**
     * Définit la valeur de la propriété sousTachesTerminees.
     * 
     */
    public void setSousTachesTerminees(int value) {
        this.sousTachesTerminees = value;
    }

}
