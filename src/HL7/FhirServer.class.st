Class {
	#name : 'FhirServer',
	#superclass : 'Object',
	#instVars : [
		'baseUrl'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'as yet unclassified' }
FhirServer class >> poc [

	| srv |
	srv := self new.
	srv base: 'http://vgas5954.vgregion.se:8082/fhir/'.
	^ srv
]

{ #category : 'accessing' }
FhirServer >> base [

	^baseUrl
]

{ #category : 'accessing' }
FhirServer >> base: aBaseUrl [
baseUrl:=aBaseUrl 
]

{ #category : 'action' }
FhirServer >> createResource: aRes [

	| cl |
	cl := self fhirClient.
	cl addPath: aRes resourceType.
	aRes ifNoneExist ifNotNil: [ :id | cl headerAt: 'If-None-Exist' put: 'identifier=' , id ].
	cl contents: aRes asDictionary;
		contentType: 'application/fhir+json'.
	cl post
]

{ #category : 'action' }
FhirServer >> deleteAppointments [

	| cl |
	cl := self fhirClient.
	cl addPath: { 'Appointment' }.
	cl queryAt:'_lastUpdated' put: 'ge2000-01-01'.
	cl delete.
]

{ #category : 'accessing' }
FhirServer >> fhirClient [

	| cl |
	cl := ZnClient new url: self base.
	cl
		forJsonREST;
		enforceHttpSuccess: true;
		logToTranscript.
	^ cl
]

{ #category : 'data' }
FhirServer >> getBookingsForPatient: aPatientID [
	"/Appointment?patient.identifier=191212121212&_include=Appointment:patient&_include=Appointment:location"

	| cl bokningar |
	cl := self fhirClient.
	cl addPath: { 'Appointment' }.
	cl
		queryAt: 'patient.identifier' put: aPatientID;
		queryAt: 'status' put: 'booked'.
	cl queryAt: '_include' add: 'Appointment:patient'.
	cl get.
	bokningar := self parseBookingsPatient: cl contents.
	^ bokningar
]

{ #category : 'data' }
FhirServer >> getOrganization: aHsaId [
	"/Organization?identifier=SE2321000131-E000000000102"

	| cl org |
	cl := self fhirClient.
	cl addPath: { 'Organization' }.
	cl
		queryAt: 'identifier' put: aHsaId.
	cl get.
	org := self parseOrganization: cl contents.
	^ org
]

{ #category : 'initialization' }
FhirServer >> initialize [

	super initialize.
	
]

{ #category : 'data' }
FhirServer >> parseBookingsPatient: aResultSet [

	| dict entry   rawPat patients rawAppt appts rawLoc locations res participant refId   |
	aResultSet total = 0 ifTrue: [ ^ #(  ) ].
	entry := aResultSet at: #entry.

	rawPat := entry select: [ :e | (e at: #resource at: #resourceType) = 'Patient' ].
	patients := Dictionary new.
	rawPat do: [ :p | |pat|
			pat := FhirPatient new fromDictionary: (p at: #resource).
			patients at: pat id put: pat ].
	"-------------------------------"
	rawLoc := entry select: [ :e | (e at: #resource at: #resourceType) = 'Location' ].
	locations := Dictionary new.
	rawLoc do: [ :l |
			res := l at: #resource.
			dict := Dictionary new.
			dict at: #id put: (res at: #id).
			dict at: #name put: (res at: #name).
			locations at: (dict at: #id) put: dict ].
	"--------------------------------"
	rawAppt := entry select: [ :e | (e at: #resource at: #resourceType) = 'Appointment' ].
	appts := rawAppt collect: [ :a |
			         res := a at: #resource.
			         dict := Dictionary new.
			         dict at: #start put: (res at: #start).
			         dict at: #end put: (res at: #end).
			         participant := (res at: #participant) detect: [ :p | (p at: #actor at: #reference) beginsWith: 'Patient' ].
			         refId := ('/' split: (participant at: #actor at: #reference)) second.
			         dict at: #pat put: (patients at: refId).
			         "participant := (res at: #participant) detect: [ :p | (p at: #actor at: #reference) beginsWith: 'Location' ].
			         refId := ('/' split: (participant at: #actor at: #reference)) second.
			         dict at: #loc put: (locations at: refId)."
			         dict ].
	appts := appts asSortedCollection: [ :a :b | (a at: #start) <= (b at: #start) ].
	^ appts
]

{ #category : 'data' }
FhirServer >> parseBookingsPatient_orig: aResultSet [

	| dict entry locations appts rawAppt rawLoc res participant refId patients rawPat |
	aResultSet total = 0 ifTrue: [ ^ #(  ) ].
	entry := aResultSet at: #entry.

	rawPat := entry select: [ :e | (e at: #resource at: #resourceType) = 'Patient' ].
	patients := Dictionary new.
	rawPat do: [ :p |
			res := p at: #resource.
			dict := Dictionary new.
			dict at: #id put: (res at: #id).
			dict at: #patNr put: ((res at: #identifier) first at: #value).
			dict at: #name put: ((res at: #name) first at: #given) first asString , ' ' , ((res at: #name) first at: #family).
			patients at: (dict at: #id) put: dict ].
	"-------------------------------"
	rawLoc := entry select: [ :e | (e at: #resource at: #resourceType) = 'Location' ].
	locations := Dictionary new.
	rawLoc do: [ :l |
			res := l at: #resource.
			dict := Dictionary new.
			dict at: #id put: (res at: #id).
			dict at: #name put: (res at: #name).
			locations at: (dict at: #id) put: dict ].
	"--------------------------------"
	rawAppt := entry select: [ :e | (e at: #search at: #mode) = 'match' ].
	appts := rawAppt collect: [ :a |
			         res := a at: #resource.
			         dict := Dictionary new.
			         dict at: #start put: (res at: #start).
			         dict at: #end put: (res at: #end).
			         participant := (res at: #participant) detect: [ :p | (p at: #actor at: #reference) beginsWith: 'Patient' ].
			         refId := ('/' split: (participant at: #actor at: #reference)) second.
			         dict at: #pat put: (patients at: refId).
			         participant := (res at: #participant) detect: [ :p | (p at: #actor at: #reference) beginsWith: 'Location' ].
			         refId := ('/' split: (participant at: #actor at: #reference)) second.
			         dict at: #loc put: (locations at: refId).
			         dict ].
	appts := appts asSortedCollection: [ :a :b | (a at: #start) <= (b at: #start) ].
	^ appts
]

{ #category : 'data' }
FhirServer >> parseOrganization: aDict [
	| item org |
	self assert: aDict total = 1.
	item := aDict entry first resource.
	org := FhirOrganization new.
	org alias: item alias first.
	org hsaid: item identifier first value.
	org name: item name.
	^org
]
