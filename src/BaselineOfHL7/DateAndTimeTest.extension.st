Extension { #name : 'DateAndTimeTest' }

{ #category : '*BaselineOfHL7' }
DateAndTimeTest >> testAsHl7 [

	| dt h7 |
	dt := DateAndTime readFrom: '2013-03-04T23:47:52.876+01:00' readStream.
	h7 := dt asHl7.
	self assert: h7  equals: '20130304234752'
]
