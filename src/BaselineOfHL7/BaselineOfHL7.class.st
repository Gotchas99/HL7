Class {
	#name : 'BaselineOfHL7',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfHL7',
	#package : 'BaselineOfHL7'
}

{ #category : 'baselines' }
BaselineOfHL7 >> baseline: spec [

	<baseline>
	spec for: #common do: [  
			spec
				baseline: 'NeoJSON' with: [ spec repository: 'github://svenvc/NeoJSON/repository' ];
				baseline: 'NeoCSV' with: [ spec repository: 'github://svenvc/NeoCSV/repository' ];
				baseline: 'NeoConsole' with: [ spec repository: 'github://svenvc/NeoConsole/src' ];
				baseline: 'Bootstrap5' with: [ spec repository: 'github://astares/Seaside-Bootstrap5:master/src' ];
				baseline: 'XMLParser' with: [ spec repository: 'github://pharo-contributions/XML-XMLParser/src' ];
				baseline: 'Teapot' with: [
						spec
							repository: 'github://zeroflag/Teapot:v{XX}/source';
							loads: #( 'Deployment' ) ];
				baseline: 'Tealight' with: [ spec repository: 'github://astares/Tealight:main/src' ].
			spec package: #HL7 with: [ spec requires: #( 'XMLParser' 'NeoJSON' 'NeoCSV' 'NeoConsole' 'Bootstrap5' ) ].
			spec
				group: 'default' with: #( 'HL7' ); 
				group: 'interactive' with: #( 'default' 'TeaLight' );
				group: 'deps' with: #( 'XMLParser' 'NeoJSON' 'NeoCSV' 'NeoConsole' 'Teapot' 'Bootstrap5' ) ]
]

{ #category : 'as yet unclassified' }
BaselineOfHL7 >> old_dependencies [
	"baseline: 'SQLite3'
			with: [ spec repository: 'github://pharo-rdbms/Pharo-SQLite3/src' ];
			baseline: 'ODBC'
			with: [ spec repository: 'github://Gotchas99/Pharo-ODBC/src' ];
			baseline: 'Seaside3'
			with: [
				spec repository: 'github://SeasideSt/Seaside:master/repository' ];"

	
]
