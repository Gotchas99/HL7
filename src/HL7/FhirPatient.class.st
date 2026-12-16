Class {
	#name : 'FhirPatient',
	#superclass : 'FhirResource',
	#instVars : [
		'id',
		'family',
		'given',
		'patId'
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

{ #category : 'instance creation' }
FhirPatient >> fromDictionary: aDict [

	self id: (aDict at: #id).
	self patId: ((aDict at: #identifier) first at: #value).
	self given:(aDict at: #name) .
	self family: (aDict at: #family)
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
FhirPatient >> id [ ^id
]

{ #category : 'accessing' }
FhirPatient >> id:anId [
id:=anId 
]

{ #category : 'accessing' }
FhirPatient >> identifier [

	^ self identifier: patId system: 'http://electronichealth.se/identifier/personnummer' 
]

{ #category : 'accessing' }
FhirPatient >> ifNoneExist [ 

	^'http://electronichealth.se/identifier/personnummer','|',patId 
]

{ #category : 'accessing' }
FhirPatient >> name [ 
^ given , ' ' , family
]

{ #category : 'accessing' }
FhirPatient >> patId [

	^ patId
]

{ #category : 'accessing' }
FhirPatient >> patId: anObject [

	patId := anObject
]
