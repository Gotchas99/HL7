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
				baseline: 'Grease' with: [
					spec
						repository: 'github://SeasideSt/Grease:v1.19.x/repository';
						loads: #( 'Core' 'Core Tests' ) ];
				baseline: 'Seaside3' with: [
					spec
						repository: 'github://SeasideSt/Seaside:master/repository';
						loads: #( 'default' ) ];
				baseline: 'Bootstrap5' with: [
					spec
						repository: 'github://astares/Seaside-Bootstrap5:master/src';
						loads: #( 'Core' 'Libraries' 'Examples' ) ];
				baseline: 'XMLParser' with: [ spec repository: 'github://pharo-contributions/XML-XMLParser/src'; loads: #( 'Core' ) ];
				baseline: 'Teapot' with: [
						spec
							repository: 'github://zeroflag/Teapot:master/source';
							loads: #( 'Deployment' 'Tools' ) ].
				" spec baseline: 'Tealight' with: [ spec repository: 'github://astares/Tealight:main/src' ]."
				
			spec
				package: 'Tealight-Web-Tools' with: [
					spec
						repository: 'github://astares/Tealight:main/src';
						requires: #( 'Teapot' ) ].	

			"requires group 'deps'"
			spec package: #HL7 with: [ spec requires: #( 'deps' ) ].
			
			spec
				group: 'default' with: #( 'HL7' );
				group: 'deps' with: #( 'Grease' 'XMLParser' 'NeoJSON' 'NeoCSV' 'NeoConsole'  'Tealight-Web-Tools' 'Seaside3' 'Bootstrap5' ) ]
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
