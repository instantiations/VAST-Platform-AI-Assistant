Extension {
	#name : 'AIChatGeneratedContentPartText'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText class >> contentPartJSONType [

	^ 'text'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText class >> fromContentPartJSON: jsonObject [

	self checkJSONObject: jsonObject hasNoOtherAttributesBesides: { self contentPartJSONType. 'thought'. 'thoughtSignature' }.
	^ self string: (jsonObject at: self contentPartJSONType) thought: (jsonObject at: 'thought' ifAbsent: [ nil ])
		thoughtSignature: (jsonObject at: 'thoughtSignature' ifAbsent: [ nil ])
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText >> contentPartJSON [

	| jsonObject |

	jsonObject := EsOrderedDictionary with: self class contentPartJSONType -> self contentPartJSONValue.
	self isThought ifNotNil: [ :value |
		jsonObject at: 'thought' put: value ].
	self thoughtSignature ifNotNil: [ :value |
		jsonObject at: 'thoughtSignature' put: value ].
	^ jsonObject
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText >> contentPartJSONValue [

	^ string
]
