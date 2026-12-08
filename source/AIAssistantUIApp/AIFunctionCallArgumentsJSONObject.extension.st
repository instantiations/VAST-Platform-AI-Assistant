Extension {
	#name : 'AIFunctionCallArgumentsJSONObject'
}

{ #category : 'Instantiation' }
AIFunctionCallArgumentsJSONObject class >> fromSavedJSON: jsonObject [

	^ self jsonObject: (jsonObject at: 'jsonObject')
]

{ #category : 'Accessing' }
AIFunctionCallArgumentsJSONObject class >> savedJSONType [

	^ 'jsonObject'
]

{ #category : 'Saving' }
AIFunctionCallArgumentsJSONObject >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'jsonObject' put: jsonObject;
		yourself
]
