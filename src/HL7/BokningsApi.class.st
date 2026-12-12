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

{ #category : 'server' }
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
BokningsApi >> packageProgram: aProgram [ 
	"ideas for more fields: genres (list),seasons (with episode count)) "

	| dict |
	dict := aProgram asDict. 
	dict
		at: #poster_thumbnail
		put: 'https://image.tmdb.org/t/p/w92' , (aProgram at: #poster_path).
	^ dict
]

{ #category : 'routes' }
BokningsApi >> patchSeason: req [ 

	| fields doc id season newSeen |
	fields := req mergedFields.
	doc := NeoJSONReader fromString: req contents.
	id := fields at: #id.
	"season := TvLibrary default seasonAt: id."
	newSeen := (doc at: #newStatus) = true
		           ifTrue: [ 'seen' ]
		           ifFalse: [
				           (doc at: #newStatus) = false
					           ifTrue: [ 'new' ]
					           ifFalse: [ doc at: #newStatus ] ].
	season viewStatus: newSeen.
	season saveToDb .
	^ 'ok'
]

{ #category : 'routes' }
BokningsApi >> qbp: req [

	| txt h7 |
	
	txt := req contents.
	h7 := (H7Parser
		      on: txt)
		      parse.
		self halt.
	^ 'QBP responder'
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
