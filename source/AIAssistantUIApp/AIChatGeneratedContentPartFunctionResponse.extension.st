Extension {
	#name : 'AIChatGeneratedContentPartFunctionResponse'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse class >> fromSavedJSON: jsonObject [

	^ self
		id: (jsonObject at: 'id')
		name: (jsonObject at: 'name')
		response: (jsonObject at: 'response')
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse class >> savedJSONType [

	^ 'functionResponse'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'id' put: id;
		at: 'name' put: name;
		at: 'response' put: response;
		yourself
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' id: '.
	id storeOn: stream.
	stream nextPutAll: ' name: '.
	name storeOn: stream.
	stream nextPutAll: ' response: '.
	response storeOn: stream.
	stream nextPut: $).
]
