Class {
	#name : 'FhirResource',
	#superclass : 'Object',
	#instVars : [
		'profile'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'converting' }
FhirResource >> asDictionary [

	| dict |
	dict := Dictionary new. 
	dict at: #resourceType put: self resourceType.
	dict at: #meta put: {(#profile -> { self profile })} asDictionary.
	^ dict
]

{ #category : 'converting' }
FhirResource >> asJson [

	| dict |
	dict := self asDictionary.
	^ NeoJSONWriter toStringPretty: dict
]

{ #category : 'accessing' }
FhirResource >> identifier: aCode system: aSystem [

	| dict  |
	dict := Dictionary new.
	dict
		at: #system put:aSystem;
		at: #value put: aCode.
	^ dict
]

{ #category : 'accessing' }
FhirResource >> ifNoneExist [

	^ nil
]

{ #category : 'initialization' }
FhirResource >> initialize [

	super initialize.
]

{ #category : 'accessing' }
FhirResource >> profile [

	^profile ifNil:[ 'https://fhir.vgregion.se/ig/scheduling/StructureDefinition/VGRSchedulingAppointment']
]

{ #category : 'accessing' }
FhirResource >> resourceType [

	"self subclassResponsibility"
	^self class name allButFirst:4.
]
