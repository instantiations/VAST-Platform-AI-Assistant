Extension {
	#name : 'AIChat'
}

{ #category : 'Instance Creation' }
AIChat class >> fromSavedJSON: jsonObject [

	| version |

	version := jsonObject at: 'version' ifAbsent: [ nil ].
	version = self savedJSONVersion ifFalse: [
		Error signal: ('Unsupported chat file version: %1' bindWith: version) ].

	^ self
		systemInstruction: (jsonObject at: 'systemInstruction')
		model: ((jsonObject at: 'model') ifNotNil: [ :modelLabel | AIAbstractModel labeled: modelLabel ])
		filePaths: (OrderedCollection withAll: ((jsonObject at: 'filePaths') collect: [ :path | CfsPath named: path ]))
		userMessages: (OrderedCollection withAll: ((jsonObject at: 'userMessages') collect: [ :messageJSON | AIChatUserMessage fromSavedJSON: messageJSON ]))
		nextObjectHandle: (jsonObject at: 'nextObjectHandle')
		nextWorkspaceHandle: (jsonObject at: 'nextWorkspaceHandle')
]

{ #category : 'Accessing' }
AIChat class >> savedJSONVersion [

	^ 1
]

{ #category : 'Accessing' }
AIChat >> activeWorkspaces [

	^ workspaceRegistry activeWorkspaces
]

{ #category : 'Actions' }
AIChat >> resetTextSegmentLayout [

	self textSegments do: [ :textSegment | textSegment resetLayout ]
]

{ #category : 'Saving' }
AIChat >> savedJSON [

	^ EsOrderedDictionary new
		at: 'version' put: self class savedJSONVersion;
		at: 'systemInstruction' put: systemInstruction;
		at: 'model' put: (model ifNotNil: [ model label ]);
		at: 'filePaths' put: (filePaths collect: [ :filePath | filePath originalName ]);
		at: 'userMessages' put: (userMessages collect: [ :userMessage | userMessage savedJSON ]);
		at: 'nextObjectHandle' put: objectRegistry nextHandle;
		at: 'nextWorkspaceHandle' put: workspaceRegistry nextWorkspaceHandle;
		yourself
]

{ #category : 'Actions' }
AIChat >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' systemInstruction: '.
	systemInstruction storeOn: stream.
	stream nextPutAll: ' model: ('.
	AIAbstractModel storeOn: stream.
	stream nextPutAll: ' labeled: '.
	model label storeOn: stream.
	stream nextPutAll: ') filePaths: ('.
	(filePaths collect: [ :filePath | filePath originalName ]) storeOn: stream.
	stream nextPutAll: ' collect: [ :name | CfsPath named: name ])'.
	stream nextPutAll: ' userMessages: '.
	userMessages storeOn: stream.
	stream nextPutAll: ' nextObjectHandle: '.
	objectRegistry nextHandle storeOn: stream.
	stream nextPutAll: ' nextWorkspaceHandle: '.
	workspaceRegistry nextWorkspaceHandle storeOn: stream.
	stream nextPut: $).
]

{ #category : 'Not categorized' }
AIChat >> writeFormattedOn: stream [

	userMessages do: [ :userMessage | userMessage writeFormattedOn: stream ] separatedBy: [ stream newLine ]
]
