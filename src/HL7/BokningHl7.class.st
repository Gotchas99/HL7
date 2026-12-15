Class {
	#name : 'BokningHl7',
	#superclass : 'Object',
	#instVars : [
		'client'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'content' }
BokningHl7 >> createAppt: h7 [

	| appt f3 |
	appt := FhirAppointment new.
	appt status: 'booked'.
	appt bookingApp: h7 msh sendingApplicationUID.
	appt bookingId: ((h7 segment: #sch) at: 2) last txt.
	appt startTime: ((h7 segment: #TQ1) at: 7) last dateValue .
	appt endTime: ((h7 segment: #TQ1) at: 8) last dateValue .
	appt addPatient: h7 pid patientId displayName: nil.
	f3 := ((h7 segment: 'PV1') at: 3) last.
	appt addOrganization: (f3 at: 1) displayName: ''.
	^ appt
]

{ #category : 'content' }
BokningHl7 >> createPatient: h7 [

	| pat  |
	pat := FhirPatient new.
	pat patid: h7 patientId .
	pat given: h7 pid given.
	pat family: h7 pid family.
	^ pat
]

{ #category : 'content' }
BokningHl7 >> enterAppointmentWorker [

	| siu apps pats |
	client := self fhirClient.
	client addPath: { 'Appointment' }.
	siu := self readFile.
	pats := siu collect: [ :e | self createPatient: e ].
	pats do: [ :res | FhirServer poc createResource: res ].
	apps := siu collect: [ :e | self createAppt: e ].
	apps do: [ :res | FhirServer poc createResource: res ].
	client := nil
]

{ #category : 'content' }
BokningHl7 >> enterAppointments [

	| loader |
	loader := [ self enterAppointmentWorker ] forkAt: Processor userBackgroundPriority named: 'FHIR Appt load'
]

{ #category : 'private' }
BokningHl7 >> fhirClient [

	^FhirServer poc fhirClient .
	"| base cl |
	base := 'http://vgas5954.vgregion.se:8082/fhir/'.
	cl := ZnClient new url: base.
	cl
		forJsonREST;
		enforceHttpSuccess: true;
		logToTranscript.
	^ cl"
]

{ #category : 'content' }
BokningHl7 >> processMsg: aHl7Msg [

	| res |
	res := self createPatient: aHl7Msg.
	FhirServer poc createResource: res.
	res := self createAppt: aHl7Msg.
	FhirServer poc createResource: res 
]

{ #category : 'content' }
BokningHl7 >> readFile [

	| fld file tmp |
	fld := 'C:\Users\chras8\OneDrive - Västra Götalandsregionen\VGR DataHub - Dokument\General\02 PoC\Aktiva\Bokning\Arbetsmaterial\Testdata'
		       asFileReference.
	file := fld / 'HL7_SIU_Demo.txt'.
	tmp := '----------' split: file contents.
	tmp := tmp collect: [ :msg | (H7Parser on: msg) parse ].
	^ tmp
]

{ #category : 'content' }
BokningHl7 >> storeApp: appt [

	FhirServer poc createResource: appt.
]

{ #category : 'content' }
BokningHl7 >> storePatient: aPatient [

	FhirServer poc createResource: aPatient.

]
