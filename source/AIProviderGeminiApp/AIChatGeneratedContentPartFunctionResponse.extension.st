Extension {
	#name : 'AIChatGeneratedContentPartFunctionResponse'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse class >> contentPartJSONType [

	^ 'functionResponse'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse class >> fromContentPartJSON: jsonObject [

	| typeJSONObject |

	self checkJSONObject: jsonObject hasNoOtherAttributesBesides: { self contentPartJSONType }.
	typeJSONObject := jsonObject at: self contentPartJSONType.
	^ self id: (typeJSONObject at: 'id' ifAbsent: [ nil ]) name: (typeJSONObject at: 'name') response: (typeJSONObject at: 'response')
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse >> contentPartJSON [

	^ EsOrderedDictionary with: self class contentPartJSONType -> self contentPartJSONValue
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionResponse >> contentPartJSONValue [

	| jsonValue |

	jsonValue := EsOrderedDictionary new.
	id ifNotNil: [
		jsonValue at: 'id' put: id ].
	jsonValue
		at: 'name' put: name;
		at: 'response' put: response.
	^ jsonValue
]
