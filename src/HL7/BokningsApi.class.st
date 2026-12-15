Class {
	#name : 'BokningsApi',
	#superclass : 'Object',
	#instVars : [
		'teapot'
	],
	#classVars : [
		'Default'
	],
	#category : 'HL7-FHIR',
	#package : 'HL7',
	#tag : 'FHIR'
}

{ #category : 'accessing' }
BokningsApi class >> default [ 

	^ Default ifNil: [ Default := self new ]
]

{ #category : 'class initialization' }
BokningsApi class >> initialize [ 

	
	SessionManager default registerUserClassNamed: self name.
	self startUp: true.
]

{ #category : 'accessing' }
BokningsApi class >> restartDefault [ 

	<script>
	self stopDefault.
	^ self startDefault
]

{ #category : 'accessing' }
BokningsApi class >> shutDown: quitting [
	"Our system shutDown hook: stop all servers we manage"

	quitting ifTrue: [ self stopDefault ] 
]

{ #category : 'accessing' }
BokningsApi class >> startDefault [ 
<script>
	^ self default start
]

{ #category : 'accessing' }
BokningsApi class >> startUp: resuming [ 
	"Our system startUp hook: start all servers we manage.
	We do this using deferred startup actions to allow normal error handling."

	(resuming ) ifTrue: [
		SessionManager default currentSession addDeferredStartupAction: [
			self startDefault ] ]
]

{ #category : 'accessing' }
BokningsApi class >> stopAll [ 
	<script>
	Teapot stopAll 
]

{ #category : 'accessing' }
BokningsApi class >> stopDefault [ 
<script>
	Default ifNotNil: [
		Default stop.
		Default := nil ]
]

{ #category : 'as yet unclassified' }
BokningsApi >> ackTemplate [

	^ '
MSH|^~\&|{msh5}|{msh6}|{msh3}|{msh4}|{msgtime}||RSP^Z01^RSP_K11|{new_msgid}|P|2.6
MSA|AA|{old_msgid}
QAK|Q001|{outcome}
{qpd}
'
]

{ #category : 'routes' }
BokningsApi >> bokning: req [
	

	| txt b7 res msg |
	txt := req contents.
	msg := (H7Parser on: txt) parse.
	b7 := BokningHl7 new.
	res := b7 createPatient: msg.
	FhirServer poc createResource: res.
	res := b7 createAppt: msg.
	FhirServer poc createResource: res.
	^ 'boknings-api'
]

{ #category : 'routes' }
BokningsApi >> bokningar: pnr [

	^'inget'
]

{ #category : 'routes' }
BokningsApi >> cors: req [ 

	| resp |
	resp := TeaResponse code: 204.
	resp headerName: 'Access-Control-Allow-Origin' value: '*'.
	resp
		headerName: 'Access-Control-Allow-Methods'
		value: 'POST, GET, OPTIONS, PUT, PATCH'.
	resp headerName: 'Access-Control-Allow-Headers' value: 'content-type'.
	"self traceCr: 'CORS options'."
	^ resp
]

{ #category : 'routes' }
BokningsApi >> createAck: h7 outcome: anOutcome [
	"outcome: true or false whether anything was found"

	| res dict |
	dict := Dictionary new.
	dict at: #msh3 put: (h7 msh at: 5) last txt.
	dict at: #msh4 put: (h7 msh at: 6) last txt.
	dict at: #msh5 put: (h7 msh at: 3) last txt.
	dict at: #msh6 put: (h7 msh at: 4) last txt.
	dict at: #msgtime put: DateAndTime now asHl7.
	dict at: #new_msgid put: UUID new.
	dict at: #old_msgid put: (h7 msh at: 10) last value.
	dict at: #outcome put: (anOutcome
			 ifTrue: [ 'AA' ]
			 ifFalse: [ 'NF' ]).
	dict at: #qpd put: (h7 segment: #QPD) txt.
	self halt.
	res := self ackTemplate format: dict.
	^ res
]

{ #category : 'routes' }
BokningsApi >> fhirHook: req [
 
	req inspect.
	^ 'ok'
]

{ #category : 'server' }
BokningsApi >> old_routes [
"GET: '/seasons' -> [ :req | self seasons: (req at: #id) ];
		GET: '/status' -> [ :req | self status ];
		PATCH: 'season' -> [ :req | self patchSeason: req ]."
	"before:
			'*' -> [ :req | self traceCr: 'Teapot: ' , req uri asString ];"

	"serveStatic: '/statics' from: TuLibrary default postPath;
		GET: '/tags' -> [ :req | TuLibrary default tags ];
		GET: '/posts' -> [ :req |
				TuLibrary default
					postsHaving: (req at: #having)
					butNot: (req at: #not) ];
		PUT: '/post'
			-> [ :req | TuLibrary default updatePost: (req at: #id) with: req ];
		PUT: '/content' -> [ :req |
				TuLibrary default
					updateContentInPost: (req at: #post_id)
					id: (req at: #id)
					with: req ]."

	""

	
]

{ #category : 'routes' }
BokningsApi >> qbp: req [

	| txt h7 ack |
	txt := req contents.
	h7 := (H7Parser on: txt) parse.
	ack := self createAck: h7 outcome:true.
	"self halt."
	^ ack
	"^ 'QBP responder'"
]

{ #category : 'server' }
BokningsApi >> restartServer [ 

	<script: 'self  restartDefault'>
self stop;start	 .
]

{ #category : 'server' }
BokningsApi >> start [

	teapot ifNotNil: [ self stop ].
	teapot := Teapot configure: { (#debugMode -> true) }.
	"HL7, inte json (#defaultOutput -> #json)."
	teapot
		after: '*' -> [ :req :resp | resp headers at: 'Access-Control-Allow-Origin' put: '*' ];
		OPTIONS: '*' -> [ :req | self cors: req ];
		GET: '/' -> 'Boknings-API';
		GET: '/bokningar/<pnr>' -> [ :req | self bokningar: #pnr ];
		POST: '/bokning' -> [ :req | self bokning: req ];
		POST: '/fhir-hook/*' -> [ :req | self fhirHook: req ];
		PUT: '/fhir-hook/*' -> [ :req | self fhirHook: req ];
		POST: '/qbp' -> [ :req | self qbp: req ];
		GET: '/status' -> [ :req | self status ].
	teapot start
]

{ #category : 'routes' }
BokningsApi >> status [ 

	| raw |
	raw := 'Up and running'.
	^ raw
]

{ #category : 'server' }
BokningsApi >> stop [ 

	teapot ifNotNil: [
		teapot stop.
		teapot := nil ]
]
