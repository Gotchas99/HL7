Class {
	#name : 'H7Segment',
	#superclass : 'H7Entity',
	#instVars : [
		'txt',
		'config',
		'fields'
	],
	#classInstVars : [
		'fieldCat'
	],
	#category : 'HL7-Core',
	#package : 'HL7',
	#tag : 'Core'
}

{ #category : 'initialization' }
H7Segment class >> fieldCat [

	^ fieldCat ifNil:[ #(  )]
]

{ #category : 'field definition' }
H7Segment class >> fields [

	^#()
]

{ #category : 'initialization' }
H7Segment class >> initialize [

	self allSubclassesDo: [ :cl | cl initialize].
		fieldCat := Dictionary newFromPairs: self fields 
]

{ #category : 'instance creation' }
H7Segment class >> on: aString config: aConf [

	^ self new on: aString config: aConf
]

{ #category : 'instance creation' }
H7Segment class >> segmentFromLine: aSegLine [

	| code |
	code := ($| split: aSegLine) first trimBoth. 
	^ self allSubclasses detect: [ :c | c name = code asSymbol ] ifNone: [ Error signal: 'Not found segment:' , code ]
]

{ #category : 'accessing' }
H7Segment >> at:anIndex [
^fields at: anIndex 
]

{ #category : 'accessing' }
H7Segment >> at: anIndex ifAbsent: aBlock [

	^ fields at: anIndex ifAbsent: aBlock
]

{ #category : 'accessing' }
H7Segment >> fields [

	^ fields 
]

{ #category : 'inspecting' }
H7Segment >> inspectionSegment: aBuilder [

	<inspectorPresentationOrder: -10 title: 'HL7 Segment'>
	^ aBuilder newTable
		  addColumn: ((SpIndexTableColumn title: 'Index' evaluated: #first) width: 15);
		  addColumn: (SpStringTableColumn title: 'Field' evaluated: #second);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: #last);
		  items: self parse;
		  yourself
]

{ #category : 'inspecting' }
H7Segment >> inspectionString [

	<XinspectorPresentationOrder: -10 title: 'HL7 Segment'>
	^ SpTablePresenter new
		  addColumn: ((SpStringTableColumn title: 'Index' evaluated: #first) width: 15);
		  addColumn: (SpStringTableColumn title: 'Field' evaluated: #second);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: #last);
		  items: self parse;
		  yourself
]

{ #category : 'instance creation' }
H7Segment >> on: aString config: aConf [

	txt := aString.
	config := aConf.
	self parse 
]

{ #category : 'instance creation' }
H7Segment >> parse [

	| pieces flds |
	pieces := txt splitOn: (config at: #fs).
	flds := self parseFields: pieces.
	^ flds
]

{ #category : 'instance creation' }
H7Segment >> parseField: piece [

	| tmp |
	tmp := H7Field on: piece. 
	^ tmp
]

{ #category : 'instance creation' }
H7Segment >> parseFields: pieces [
"returns a list of fields, with an array for each field:
index, fieldname, H7Field with the value"
	| fldName |
	fields := pieces allButFirst withIndexCollect: [ :each :index |
			          fldName := self class fieldCat at: index ifAbsent: [ '***' ].
			          Array with: index with: fldName with: (self parseField: each) ].
	^ fields
]

{ #category : 'accessing' }
H7Segment >> segType [
^self class name
]

{ #category : 'accessing' }
H7Segment >> txt [
^txt
]
