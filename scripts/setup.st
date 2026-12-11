"Build a working image for HL7: fresh clone of my repo, then load the baseline"
| clone |
clone := FileLocator imageDirectory / 'pharo-local' / 'iceberg' / 'Gotchas99' / 'HL7'.
clone exists ifTrue: [ clone deleteAll ].

Metacello new
	baseline: 'HL7';
	repository: 'github://Gotchas99/HL7:main/src';
	onConflictUseLoaded;
	onUpgrade: [ :ex | ex useLoaded ];
	onWarningLog;
	load
