Class {
	#name : 'AdAuthenticator',
	#superclass : 'Object',
	#instVars : [
		'host',
		'port',
		'useTls'
	],
	#category : 'HL7-PatSummary',
	#package : 'HL7',
	#tag : 'PatSummary'
}

{ #category : 'accessing' }
AdAuthenticator class >> host: aString [

	^ self host: aString port:636 useTls:true.
]

{ #category : 'as yet unclassified' }
AdAuthenticator class >> host: aString port: anInteger useTls: aBoolean [
	^ self new setHost: aString port: anInteger useTls: aBoolean
]

{ #category : 'initialization' }
AdAuthenticator >> authenticate: username password: password [
	"Answer true if AD accepts a simple bind with these credentials over LDAPS"

	| stream request code |
	(username isEmpty or: [ password isEmpty ]) ifTrue: [ ^ false ].
	stream := self openStream.
	code := [
		        request := self bindRequestFor: username password: password.
		        stream nextPutAll: request.
		        stream flush. 
		        self readResultCodeFrom: stream ] ensure: [ stream close ].
	^ code = 0
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> bindRequestFor: username password: password [
	"LDAP BindRequest, version 3, simple authentication (RFC 4511)"
	| messageId version name secret bind |
	messageId := self tag: 16r02 content: #[1].
	version := self tag: 16r02 content: #[3].
	name := self tag: 16r04 content: username utf8Encoded.
	secret := self tag: 16r80 content: password utf8Encoded.
	bind := self tag: 16r60 content: version , name , secret.
	^ self tag: 16r30 content: messageId , bind
]

{ #category : 'initialization' }
AdAuthenticator >> initialize [ 
port := 636
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> openStream [
	| stream |
	useTls ifFalse: [
		stream := SocketStream openConnectionToHostNamed: host port: port.
		stream binary.
		stream timeout: 10.
		^ stream ].
	^ self openTlsStream
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> openTlsStream [

	| address socket stream |
	address := NetNameResolver addressForName: host.
	socket := Socket newTCP.
	socket connectTo: address port: port.
	stream := ZdcSecureSocketStream on: socket.
	stream timeout: 10.
	stream sslSession serverName: host.
	OSPlatform current isWindows
		ifTrue: [ stream sslSession certificateName: 'datahub-poc.vgregion.se'. ].	
	stream connect.
	^ stream
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> readElementFrom: aStream [
	"Read one BER element and answer its content bytes"
	| length count |
	aStream next.
	length := aStream next.
	length > 127 ifTrue: [
		count := length - 128.
		length := 0.
		count timesRepeat: [ length := (length bitShift: 8) + aStream next ] ].
	^ aStream next: length
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> readResultCodeFrom: stream [
	"BindResponse: SEQUENCE { messageID, [APPLICATION 1] { resultCode, ... } }"
	| message response result |
	message := (self readElementFrom: stream) readStream.
	self readElementFrom: message.
	response := (self readElementFrom: message) readStream.
	result := self readElementFrom: response.
	^ result first
]

{ #category : 'initialization' }
AdAuthenticator >> setHost: aString [
	host := aString.
	
]

{ #category : 'initialization' }
AdAuthenticator >> setHost: aString port: anInteger useTls: aBoolean [
	host := aString.
	port := anInteger.
	useTls := aBoolean
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> tag: tagByte content: bytes [
	^ ByteArray streamContents: [ :out |
		out nextPut: tagByte.
		self writeLength: bytes size on: out.
		out nextPutAll: bytes ]
]

{ #category : 'as yet unclassified' }
AdAuthenticator >> writeLength: anInteger on: out [
	| bytes rest |
	anInteger < 128 ifTrue: [ ^ out nextPut: anInteger ].
	bytes := OrderedCollection new.
	rest := anInteger.
	[ rest > 0 ] whileTrue: [
		bytes addFirst: (rest bitAnd: 255).
		rest := rest bitShift: -8 ].
	out nextPut: 128 + bytes size.
	out nextPutAll: bytes asByteArray
]
