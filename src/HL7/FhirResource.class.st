Class {
	#name : 'FhirResource',
	#superclass : 'Object',
	#instVars : [
		'profile',
		'id'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'instance creation' }
FhirResource class >> new: aResDictionary [

	| classname |
	classname := 'Fhir' , aResDictionary resourceType.
	^ (Smalltalk globals classNamed: classname) new fromDictionary: aResDictionary
]

{ #category : 'converting' }
FhirResource >> asDictionary [

	| dict |
	dict := Dictionary new. 
	dict at: #resourceType put: self resourceType.
	self profile ifNotNil: [ :prf | dict at: #meta put: { (#profile -> { prf }) } asDictionary ].
	^ dict
]

{ #category : 'converting' }
FhirResource >> asJson [

	| dict |
	dict := self asDictionary.
	^ NeoJSONWriter toStringPretty: dict
]

{ #category : 'accessing' }
FhirResource >> id [

	^ id
]

{ #category : 'accessing' }
FhirResource >> id: anObject [

	id := anObject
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

	^ nil
]

{ #category : 'accessing' }
FhirResource >> resourceType [

	"self subclassResponsibility"
	^self class name allButFirst:4.
]

{ #category : 'accessing' }
FhirResource >> typeId [

	^ self resourceType ,'/', id
]
