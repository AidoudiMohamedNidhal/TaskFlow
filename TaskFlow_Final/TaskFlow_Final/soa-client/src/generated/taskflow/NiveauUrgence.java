
package generated.taskflow;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlType;


/**
 * <p>Classe Java pour niveauUrgence complex type.
 * 
 * <p>Le fragment de schéma suivant indique le contenu attendu figurant dans cette classe.
 * 
 * <pre>
 * &lt;complexType name="niveauUrgence">
 *   &lt;complexContent>
 *     &lt;restriction base="{http://www.w3.org/2001/XMLSchema}anyType">
 *       &lt;sequence>
 *         &lt;element name="priorite" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/>
 *         &lt;element name="dateEcheance" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/>
 *       &lt;/sequence>
 *     &lt;/restriction>
 *   &lt;/complexContent>
 * &lt;/complexType>
 * </pre>
 * 
 * 
 */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "niveauUrgence", propOrder = {
    "priorite",
    "dateEcheance"
})
public class NiveauUrgence {

    protected String priorite;
    protected String dateEcheance;

    /**
     * Obtient la valeur de la propriété priorite.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getPriorite() {
        return priorite;
    }

    /**
     * Définit la valeur de la propriété priorite.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setPriorite(String value) {
        this.priorite = value;
    }

    /**
     * Obtient la valeur de la propriété dateEcheance.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getDateEcheance() {
        return dateEcheance;
    }

    /**
     * Définit la valeur de la propriété dateEcheance.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setDateEcheance(String value) {
        this.dateEcheance = value;
    }

}
