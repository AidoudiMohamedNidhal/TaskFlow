
package generated.taskflow;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlType;


/**
 * <p>Classe Java pour joursRestants complex type.
 * 
 * <p>Le fragment de schéma suivant indique le contenu attendu figurant dans cette classe.
 * 
 * <pre>
 * &lt;complexType name="joursRestants">
 *   &lt;complexContent>
 *     &lt;restriction base="{http://www.w3.org/2001/XMLSchema}anyType">
 *       &lt;sequence>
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
@XmlType(name = "joursRestants", propOrder = {
    "dateEcheance"
})
public class JoursRestants {

    protected String dateEcheance;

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
