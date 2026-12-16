Class {
	#name : 'FhirOrganization',
	#superclass : 'FhirResource',
	#instVars : [
		'id',
		'name',
		'alias',
		'hsaid'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'accessing' }
FhirOrganization >> alias [

	^ alias
]

{ #category : 'accessing' }
FhirOrganization >> alias: anObject [

	alias := anObject
]

{ #category : 'accessing' }
FhirOrganization >> asDictionary [

	| dict |
	dict := super asDictionary.
	dict
		at: #name put: self name;
		at: #alias put: alias;
		at: #identifier put: self hsaIdentifier.
	^ dict
]

{ #category : 'instance creation' }
FhirOrganization >> fromDictionary: aDict [

	|  providedById |
	id := aDict at: #id.
	hsaid := aDict identifier value.
	name := aDict name.
	alias := aDict alias first.
]

{ #category : 'accessing' }
FhirOrganization >> hsaIdentifier [

	| dict |
	dict := Dictionary new.
	dict
		at: #system put: 'urn:oid:1.2.752.29.4.19';
		at: #value put: hsaid.
	^ dict
]

{ #category : 'accessing' }
FhirOrganization >> hsaid [

	^ hsaid
]

{ #category : 'accessing' }
FhirOrganization >> hsaid: anObject [

	hsaid := anObject
]

{ #category : 'accessing' }
FhirOrganization >> ifNoneExist [

	^ 'urn:oid:1.2.752.29.4.19' , '|' , hsaid
]

{ #category : 'accessing' }
FhirOrganization >> name [

	^ name
]

{ #category : 'accessing' }
FhirOrganization >> name: anObject [

	name := anObject
]
