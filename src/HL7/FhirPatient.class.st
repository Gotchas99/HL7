Class {
	#name : 'FhirPatient',
	#superclass : 'FhirResource',
	#instVars : [
		'patid',
		'family',
		'given'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'converting' }
FhirPatient >> asDictionary [

	| dict  |
	dict := super asDictionary.
	dict 
		at:#name put: self name;
		at: #identifier put: self identifier.
	^ dict
]

{ #category : 'accessing' }
FhirPatient >> family [

	^ family
]

{ #category : 'accessing' }
FhirPatient >> family: anObject [

	family := anObject
]

{ #category : 'accessing' }
FhirPatient >> given [

	^ given
]

{ #category : 'accessing' }
FhirPatient >> given: anObject [

	given := anObject
]

{ #category : 'accessing' }
FhirPatient >> identifier [

	^ self identifier: patid system: 'http://electronichealth.se/identifier/personnummer' 
]

{ #category : 'accessing' }
FhirPatient >> ifNoneExist [ 

	^'http://electronichealth.se/identifier/personnummer','|',patid 
]

{ #category : 'accessing' }
FhirPatient >> name [

	^ Dictionary new
		at: #family put: family;
		at: #given put: given;
		yourself

]

{ #category : 'accessing' }
FhirPatient >> patid [

	^ patid
]

{ #category : 'accessing' }
FhirPatient >> patid: anObject [

	patid := anObject
]
