Class {
	#name : 'FhirHealthService',
	#superclass : 'FhirResource',
	#instVars : [
		'providedById',
		'id'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'instance creation' }
FhirHealthService >> fromDictionary: aDict [

	id := aDict at: #id.
	providedById := aDict providedBy reference.

]

{ #category : 'accessing' }
FhirHealthService >> providedBy [

	^ providedBy
]

{ #category : 'accessing' }
FhirHealthService >> providedBy: anObject [

	providedBy := anObject
]

{ #category : 'accessing' }
FhirHealthService >> providedById [

	^ providedById
]

{ #category : 'accessing' }
FhirHealthService >> providedById: anId [

	providedById := anId 
]
