Class {
	#name : 'NpoDiagnosis',
	#superclass : 'Npo',
	#category : 'HL7-PatSummary',
	#package : 'HL7',
	#tag : 'PatSummary'
}

{ #category : 'accessing - structure variables' }
NpoDiagnosis >> contractName [ 
^'GetDiagnosis'
]

{ #category : 'accessing - structure variables' }
NpoDiagnosis >> getPatient: aPnr [

	| patId dict reqXml cl type xml |
	patId := self templatePatientId format: { aPnr }.
	dict := Dictionary new.
	dict
		add: #targetHsaid -> Rtjp asynjaTest;
		add: #contract -> self contractName;
		add: #major -> self majorVersion;
		add: #patientId -> patId.
	reqXml := self templateReq format: dict.

	cl := Rtjp qa ineraKlient .
	cl url: 'vp' asUrl / self contractName / self majorVersion.
	cl headerAt: 'SOAPAction' put: self soapAction.
	type := ZnMimeType applicationXml setCharSetUTF8.
	cl entity: (ZnEntity with: reqXml type: type).
	cl post.
	xml := cl response contents.
	^ XMLDOMParser parse: xml
]

{ #category : 'accessing - structure variables' }
NpoDiagnosis >> majorVersion [ 
^'2'
]

{ #category : 'as yet unclassified' }
NpoDiagnosis >> soapAction [

	| dict |
	dict := Dictionary with: #contract -> self contractName with: #major -> self majorVersion.
	^ 'urn:riv:clinicalprocess:healthcond:description:{contract}Responder:{major}:{contract}' format: dict
]

{ #category : 'template' }
NpoDiagnosis >> templatePatientId [

	^ '<ns0:patientId>
         <ns1:id>{1}</ns1:id>
         <ns1:type>1.2.752.129.2.1.3.1</ns1:type>
      </ns0:patientId>'
]

{ #category : 'template' }
NpoDiagnosis >> templateReq [

	^ '<soap-env:Envelope xmlns:soap-env="http://schemas.xmlsoap.org/soap/envelope/">
    <soap-env:Header>
        <ns0:LogicalAddress xmlns:ns0="urn:riv:itintegration:registry:1">{targetHsaid}</ns0:LogicalAddress>
    </soap-env:Header>
    <soap-env:Body>
        <ns0:{contract} xmlns:ns0="urn:riv:clinicalprocess:healthcond:description:{contract}Responder:{major}" 
                          xmlns:ns1="urn:riv:clinicalprocess:healthcond:description:{major}">
            {patientId}
        </ns0:{contract}>
    </soap-env:Body>
</soap-env:Envelope>'
]
