Extension {
	#name : 'AIChatGeneratedContentPartFunctionCall'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall class >> contentPartJSONType [

	^ 'functionCall'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall class >> fromContentPartJSON: jsonObject [

	| typeJSONObject |

	self checkJSONObject: jsonObject hasNoOtherAttributesBesides: { self contentPartJSONType. 'thoughtSignature' }.
	typeJSONObject := jsonObject at: self contentPartJSONType.
	^ self id: (typeJSONObject at: 'id' ifAbsent: [ nil ]) name: (typeJSONObject at: 'name')
		arguments: (typeJSONObject at: 'args' ifAbsent: [ nil ]) thoughtSignature: (jsonObject at: 'thoughtSignature' ifAbsent: [ nil ])
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall >> contentPartJSON [

	| jsonObject |

	jsonObject := EsOrderedDictionary with: self class contentPartJSONType -> self contentPartJSONValue.
	self thoughtSignature ifNotNil: [ :value |
		jsonObject at: 'thoughtSignature' put: value ].
	^ jsonObject
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartFunctionCall >> contentPartJSONValue [

	| jsonValue |

	jsonValue := EsOrderedDictionary new.
	id ifNotNil: [
		jsonValue at: 'id' put: id ].
	jsonValue at: 'name' put: name.
	arguments ifNotNil: [
		jsonValue at: 'args' put: arguments jsonObject ].
	^ jsonValue
]
