Class {
	#name : 'QPD',
	#superclass : 'H7Segment',
	#category : 'HL7-Core',
	#package : 'HL7',
	#tag : 'Core'
}

{ #category : 'accessing' }
QPD >> patientId [  
 ^(self  at:3)last first
]
