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

{ #category : 'private' }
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
	res := self templateAck format: dict.
	^ res
]

{ #category : 'private' }
BokningsApi >> createSiuFromBooking: aBooking org: anOrg [

	| dict siu |
	dict := Dictionary new.
	dict at: #msgtime put: DateAndTime now asHl7.
	dict at: #msgid put: UUID new.
	dict at:#booking_id put: aBooking bookingId.
	dict at:#starting_time put: aBooking startTime.
	dict at:#end_time put: aBooking endTime.
	dict at:#pnr put: aBooking patient patId.
	dict at:#family put: aBooking patient family.
	dict at:#given put: aBooking patient given.
	siu := self templateSiu format: dict.
	^ siu
]

{ #category : 'private' }
BokningsApi >> createSiuFromBookings: bookings orgs: orgs [

	| msgs |
	msgs := bookings with: orgs collect: [ :b :o | self createSiuFromBooking: b org: o ]. 
	^ msgs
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

	| txt h7 ack bookings orgs pid siu_msgs resp |
	txt := req contents.
	h7 := (H7Parser on: txt) parse.
	pid := (h7 segment: #QPD) patientId.
	bookings := FhirServer poc getBookingsForPatient: pid.
	orgs := bookings collect: [ :booking |
			        | orgID |
			        orgID := booking healthService providedById.
			        FhirResource new: (FhirServer poc getResource: orgID) ].
	ack := self createAck: h7 outcome: bookings isNotEmpty.

	siu_msgs := self createSiuFromBookings: bookings orgs: orgs.
	resp := String streamContents: [ :s |
			        s << ack.
			        siu_msgs do: [ :msg | s << msg ] ].
	^ resp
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
		POST: '/qbp' -> [ :req | self qbp: req ];output: #text;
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

{ #category : 'template' }
BokningsApi >> templateAck [

	^ 'MSH|^~\&|{msh5}|{msh6}|{msh3}|{msh4}|{msgtime}||RSP^Z01^RSP_K11|{new_msgid}|P|2.6
MSA|AA|{old_msgid}
QAK|Q001|{outcome}
{qpd}
'
]

{ #category : 'template' }
BokningsApi >> templateSiu [

	^ 'MSH|^~\&|Elvis^SE2321000131-S000000013459|VGR^SE2321000131-E000000000001|Axel Encounter^SE2321000131-STST000016801|Axel Encounter^SE2321000131-STST000016801|{msgtime}||SIU^S12^SIU_S12|{msgid}||2.6||||||UNICODE UTF-8
SCH||{booking_id}||||U|AXEL|E^Efterföljande besök||||||||^^^^^^^^^U||||^^^^^^^^^N
TQ1|||||||{starting_time}|{end_time}
PID|001|{pnr}|{pnr}^^^Skatteverket&1.2.752.59^NNSWE~QA6726934^^^^HC^^20260511^20270510||{family}^{given}^^^^^N|||M|||XXXX|||||OG
PV1|0001|N|SE2321000131-F000000002328^^^||||^^^^^^^^^^^^^^^^^^^^||||||||||||||||||||||||||||||||||||||||0
ZPV||0||
RGS|001|X
'
]
