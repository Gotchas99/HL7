Extension { #name : 'DateAndTime' }

{ #category : '*HL7' }
DateAndTime >> asHl7 [
	"Answer the DateAndTime in HL7-format"

	^ String streamContents: [ :aStream | "Date"
			  self year
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true.
			  self month
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true.
			  self dayOfMonth
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true.
			  "Time"
			  self hour
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true.
			  self minute
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true.
			  self second
				  printOn: aStream
				  base: 10
				  length: 2
				  padded: true ]
]

{ #category : '*HL7' }
DateAndTime class >> fromHl7:aString [

^self readYMDHMSfromDigits: aString readStream .

]

{ #category : '*HL7' }
DateAndTime class >> neoJsonMapping: mapper [

	mapper for: self customDo: [ :mapping |
		mapping decoder: [ :string | self fromString: string ].
		mapping encoder: [ :dateAndTime | dateAndTime printString ] ]
]

{ #category : '*HL7' }
DateAndTime class >> readYMDHMSfromDigits: stream [
	"Read a separate Date and Time from stream to instanciate the receiver.
	See also #printSeparateDateAndTimeOn:"

	"sample: 20171217123850"

	| date time tmp |
	date := (DateParser
		         readingFrom: (stream next: 8) readStream
		         pattern: 'yyyymmdd') parse.
			time := Time
		        hour: (stream next: 2) asInteger
		        minute: (stream next: 2) asInteger
		        second: 00.
	stream atEnd ifFalse: [
		time := time addSeconds: (stream next: 2) asInteger ].
	tmp:= self date: date time: time.
		stream atEnd ifFalse: [tmp offset: (self readTimezoneOffsetFrom: stream)].
^tmp
]
