
package generated.taskflow;

import javax.xml.bind.JAXBElement;
import javax.xml.bind.annotation.XmlElementDecl;
import javax.xml.bind.annotation.XmlRegistry;
import javax.xml.namespace.QName;


/**
 * This object contains factory methods for each 
 * Java content interface and Java element interface 
 * generated in the generated.taskflow package. 
 * <p>An ObjectFactory allows you to programatically 
 * construct new instances of the Java representation 
 * for XML content. The Java representation of XML 
 * content can consist of schema derived interfaces 
 * and classes representing the binding of schema 
 * type definitions, element declarations and model 
 * groups.  Factory methods for each of these are 
 * provided in this class.
 * 
 */
@XmlRegistry
public class ObjectFactory {

    private final static QName _NiveauUrgence_QNAME = new QName("https://taskflow.tn/soap", "niveauUrgence");
    private final static QName _CalculerProgression_QNAME = new QName("https://taskflow.tn/soap", "calculerProgression");
    private final static QName _JoursRestantsResponse_QNAME = new QName("https://taskflow.tn/soap", "joursRestantsResponse");
    private final static QName _NiveauUrgenceResponse_QNAME = new QName("https://taskflow.tn/soap", "niveauUrgenceResponse");
    private final static QName _CalculerProgressionResponse_QNAME = new QName("https://taskflow.tn/soap", "calculerProgressionResponse");
    private final static QName _JoursRestants_QNAME = new QName("https://taskflow.tn/soap", "joursRestants");

    /**
     * Create a new ObjectFactory that can be used to create new instances of schema derived classes for package: generated.taskflow
     * 
     */
    public ObjectFactory() {
    }

    /**
     * Create an instance of {@link JoursRestants }
     * 
     */
    public JoursRestants createJoursRestants() {
        return new JoursRestants();
    }

    /**
     * Create an instance of {@link CalculerProgressionResponse }
     * 
     */
    public CalculerProgressionResponse createCalculerProgressionResponse() {
        return new CalculerProgressionResponse();
    }

    /**
     * Create an instance of {@link JoursRestantsResponse }
     * 
     */
    public JoursRestantsResponse createJoursRestantsResponse() {
        return new JoursRestantsResponse();
    }

    /**
     * Create an instance of {@link NiveauUrgenceResponse }
     * 
     */
    public NiveauUrgenceResponse createNiveauUrgenceResponse() {
        return new NiveauUrgenceResponse();
    }

    /**
     * Create an instance of {@link CalculerProgression }
     * 
     */
    public CalculerProgression createCalculerProgression() {
        return new CalculerProgression();
    }

    /**
     * Create an instance of {@link NiveauUrgence }
     * 
     */
    public NiveauUrgence createNiveauUrgence() {
        return new NiveauUrgence();
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link NiveauUrgence }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "niveauUrgence")
    public JAXBElement<NiveauUrgence> createNiveauUrgence(NiveauUrgence value) {
        return new JAXBElement<NiveauUrgence>(_NiveauUrgence_QNAME, NiveauUrgence.class, null, value);
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link CalculerProgression }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "calculerProgression")
    public JAXBElement<CalculerProgression> createCalculerProgression(CalculerProgression value) {
        return new JAXBElement<CalculerProgression>(_CalculerProgression_QNAME, CalculerProgression.class, null, value);
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link JoursRestantsResponse }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "joursRestantsResponse")
    public JAXBElement<JoursRestantsResponse> createJoursRestantsResponse(JoursRestantsResponse value) {
        return new JAXBElement<JoursRestantsResponse>(_JoursRestantsResponse_QNAME, JoursRestantsResponse.class, null, value);
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link NiveauUrgenceResponse }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "niveauUrgenceResponse")
    public JAXBElement<NiveauUrgenceResponse> createNiveauUrgenceResponse(NiveauUrgenceResponse value) {
        return new JAXBElement<NiveauUrgenceResponse>(_NiveauUrgenceResponse_QNAME, NiveauUrgenceResponse.class, null, value);
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link CalculerProgressionResponse }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "calculerProgressionResponse")
    public JAXBElement<CalculerProgressionResponse> createCalculerProgressionResponse(CalculerProgressionResponse value) {
        return new JAXBElement<CalculerProgressionResponse>(_CalculerProgressionResponse_QNAME, CalculerProgressionResponse.class, null, value);
    }

    /**
     * Create an instance of {@link JAXBElement }{@code <}{@link JoursRestants }{@code >}}
     * 
     */
    @XmlElementDecl(namespace = "https://taskflow.tn/soap", name = "joursRestants")
    public JAXBElement<JoursRestants> createJoursRestants(JoursRestants value) {
        return new JAXBElement<JoursRestants>(_JoursRestants_QNAME, JoursRestants.class, null, value);
    }

}
