Extension {
	#name : 'AIChatGeneratedContentPartFunctionCall'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall class >> fromSavedJSON: jsonObject [

	^ self
		id: (jsonObject at: 'id')
		name: (jsonObject at: 'name')
		arguments: ((jsonObject at: 'arguments') ifNotNil: [ :argumentsJSON |
			AIAbstractFunctionCallArguments fromSavedJSON: argumentsJSON ])
		thoughtSignature: (jsonObject at: 'thoughtSignature')
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall class >> savedJSONType [

	^ 'functionCall'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'id' put: id;
		at: 'name' put: name;
		at: 'arguments' put: (arguments ifNotNil: [ arguments savedJSON ]);
		at: 'thoughtSignature' put: thoughtSignature;
		yourself
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' id: '.
	id storeOn: stream.
	stream nextPutAll: ' name: '.
	name storeOn: stream.
	stream nextPutAll: ' arguments: '.
	arguments storeOn: stream.
	stream nextPutAll: ' thoughtSignature: '.
	thoughtSignature storeOn: stream.
	stream nextPut: $).
]
