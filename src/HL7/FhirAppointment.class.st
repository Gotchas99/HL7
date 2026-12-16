Class {
	#name : 'FhirAppointment',
	#superclass : 'FhirResource',
	#instVars : [
		'patient',
		'startTime',
		'endTime',
		'status',
		'participants',
		'contained',
		'bookingApp',
		'bookingId',
		'healthService'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'adding' }
FhirAppointment >> addLocation: aHsaId displayName: aString [

	| actor dict |
	actor := Dictionary new.
	actor
		at: #reference
		put: 'Location?identifier=urn:oid:1.2.752.29.4.19|' , aHsaId.
	aString isEmptyOrNil ifFalse: [ actor at: #display put: aString ].
	dict := Dictionary new.
	dict at: #actor put: actor.
	dict at: #status put: #accepted.
	participants add: dict.
	^ dict
]

{ #category : 'adding' }
FhirAppointment >> addOrganization: aHsaId displayName: aString [

	| actor dict providedBy cont |
	actor := Dictionary new.
	actor at: #reference put: '#hs1'.
	"aString isEmptyOrNil ifFalse: [ actor at: #display put: aString ]."
	dict := Dictionary new.
	dict at: #actor put: actor.
	dict at: #status put: #accepted.
	participants add: dict.

	providedBy := Dictionary new.
	providedBy at: #reference put: 'Organization?identifier=urn:oid:1.2.752.29.4.19|' , aHsaId.
	cont := Dictionary new.
	cont at: #resourceType put: #HealthcareService.
	cont at: #id put: 'hs1'.
	cont at: #providedBy put: providedBy.
	contained add: cont
]

{ #category : 'adding' }
FhirAppointment >> addPatient: personNr displayName: aString [

	| actor dict |
	actor := Dictionary new.
	actor
		at: #reference
		put:
			'Patient?identifier=http://electronichealth.se/identifier/personnummer|'
			, personNr.
	aString isEmptyOrNil ifFalse: [ actor at: #display put: aString ].
	dict:= Dictionary new.
	dict at:#actor put:actor.
	dict at: #status put: #accepted.
	participants add:dict.
	^ dict
]

{ #category : 'converting' }
FhirAppointment >> asDictionary [

	| dict |
	dict := super asDictionary.
	dict
		at: #status put: self status;
		at: #start put: startTime;
		at: #end put: endTime;
		at: #contained put:contained;
		at: #participant put: participants.
	bookingId ifNotNil: [ :x | dict at: #identifier put: self bookingIdentifier ].
	^ dict
]

{ #category : 'accessing' }
FhirAppointment >> bookingApp [

	^ bookingApp
]

{ #category : 'accessing' }
FhirAppointment >> bookingApp: aHsaId [

	bookingApp:=aHsaId 
]

{ #category : 'accessing' }
FhirAppointment >> bookingId [

	^ bookingId
]

{ #category : 'accessing' }
FhirAppointment >> bookingId: anId [

	bookingId:= anId

	
]

{ #category : 'accessing' }
FhirAppointment >> bookingIdentifier [

	| dict |
	dict := Dictionary new.
	dict
		at: #system put: bookingApp ;
		at: #value put: bookingId .
	^ dict
]

{ #category : 'accessing' }
FhirAppointment >> duration:aDuration [
endTime:=startTime + aDuration asInteger minutes
]

{ #category : 'accessing' }
FhirAppointment >> endTime [

	^ endTime
]

{ #category : 'accessing' }
FhirAppointment >> endTime: aDateAndTime [
"DateAndTime readYMDHMSfromDigits: aDateAndTime txt readStream"
	endTime := aDateAndTime
]

{ #category : 'instance creation' }
FhirAppointment >> fromDictionary: aDict [

	| patientResId hsDict |
	id := aDict at: #id.
	bookingApp := aDict identifier first system.
	bookingId := aDict identifier first value.
	startTime := aDict at: #start.
	endTime := aDict at: #end.
	patientResId := (aDict at: #participant) detect: [ :p | (p at: #actor at: #reference) beginsWith: 'Patient' ].
	"self patient: (patients at: refId)"
	hsDict := (aDict at: #contained) detect: [ :c | (c at: 'resourceType') = 'HealthcareService' ].
	healthService := FhirHealthService new fromDictionary: hsDict
]

{ #category : 'accessing' }
FhirAppointment >> healthService [ ^healthService
]

{ #category : 'accessing' }
FhirAppointment >> ifNoneExist [

	^ bookingId ifNotNil:[ bookingApp , '|' , bookingId] ifNil: [ nil ]
]

{ #category : 'initialization' }
FhirAppointment >> initialize [

	super initialize.
	participants := OrderedCollection new.
	contained  := OrderedCollection new	
]

{ #category : 'accessing' }
FhirAppointment >> patient [

^	patient 
]

{ #category : 'accessing' }
FhirAppointment >> patient:aPat [
patient := aPat 
]

{ #category : 'accessing' }
FhirAppointment >> profile [

	^ profile ifNil: [ 'https://fhir.vgregion.se/ig/scheduling/StructureDefinition/VGRSchedulingAppointment' ]
]

{ #category : 'accessing' }
FhirAppointment >> startTime [

	^ startTime
]

{ #category : 'accessing' }
FhirAppointment >> startTime: aDateAndTime [
"DateAndTime readYMDHMSfromDigits: aDateAndTime txt readStream"
	startTime := aDateAndTime
]

{ #category : 'accessing' }
FhirAppointment >> status [ ^status ifNil: [status:=#booked]
]

{ #category : 'accessing' }
FhirAppointment >> status:aStatus [

	status := aStatus 
]
