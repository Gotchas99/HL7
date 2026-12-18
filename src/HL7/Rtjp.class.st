Class {
	#name : 'Rtjp',
	#superclass : 'Object',
	#instVars : [
		'baseUrl'
	],
	#category : 'HL7-PatSummary',
	#package : 'HL7',
	#tag : 'PatSummary'
}

{ #category : 'as yet unclassified' }
Rtjp class >> asynjaTest [

	^'SE2321000131-S000000017056'
]

{ #category : 'as yet unclassified' }
Rtjp class >> meliorTest [

	^'SE2321000131-S000000002253'
]

{ #category : 'as yet unclassified' }
Rtjp class >> qa [

	^ self new baseUrl: 'https://rtjptest.vgregion.se/vp/'
]

{ #category : 'accessing' }
Rtjp >> baseUrl: aUrl [

	baseUrl:=aUrl 
]

{ #category : 'as yet unclassified' }
Rtjp >> ineraKlient [

	| cl certificate |
	certificate := 'datahub-poc.vgregion.se'.
	cl := ZnClient new url: baseUrl.
	cl certificate: certificate.
	^ cl
]
