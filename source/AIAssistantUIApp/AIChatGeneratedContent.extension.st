Extension {
	#name : 'AIChatGeneratedContent'
}

{ #category : 'Not categorized' }
AIChatGeneratedContent class >> fromSavedJSON: jsonObject [

	^ self
		modelContentParts: (OrderedCollection withAll: ((jsonObject at: 'modelContentParts') collect: [ :modelContentPartJSON |
			AIAbstractChatGeneratedContentPart fromSavedJSON: modelContentPartJSON ]))
		functionResponseParts: (OrderedCollection withAll: ((jsonObject at: 'functionResponseParts') collect: [ :functionResponsePartJSON |
			AIAbstractChatGeneratedContentPart fromSavedJSON: functionResponsePartJSON ]))
]

{ #category : 'Not categorized' }
AIChatGeneratedContent >> savedJSON [

	^ EsOrderedDictionary new
		at: 'modelContentParts' put: (modelContentParts collect: [ :modelContentPart | modelContentPart savedJSON ]);
		at: 'functionResponseParts' put: (functionResponseParts collect: [ :functionResponsePart | functionResponsePart savedJSON ]);
		yourself
]

{ #category : 'Not categorized' }
AIChatGeneratedContent >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' modelContentParts: '.
	modelContentParts storeOn: stream.
	stream nextPutAll: ' functionResponseParts: '.
	functionResponseParts storeOn: stream.
	stream nextPut: $).
]
