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
