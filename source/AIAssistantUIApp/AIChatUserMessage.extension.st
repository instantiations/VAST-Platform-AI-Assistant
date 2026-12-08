Extension {
	#name : 'AIChatUserMessage'
}

{ #category : 'Not categorized' }
AIChatUserMessage class >> fromSavedJSON: jsonObject [

	^ self
		message: (jsonObject at: 'message')
		generatedContents: (OrderedCollection withAll: ((jsonObject at: 'generatedContents') collect: [ :generatedContentJSON |
			AIChatGeneratedContent fromSavedJSON: generatedContentJSON ]))
		codeChanges: (OrderedCollection withAll: ((jsonObject at: 'codeChanges') collect: [ :codeChangeJSON |
			RefactoryChange fromSavedJSON: codeChangeJSON ]))
]

{ #category : 'Not categorized' }
AIChatUserMessage >> savedJSON [

	^ EsOrderedDictionary new
		at: 'message' put: message;
		at: 'generatedContents' put: (generatedContents collect: [ :generatedContent | generatedContent savedJSON ]);
		at: 'codeChanges' put: (codeChanges collect: [ :codeChange | codeChange savedJSON ]);
		yourself
]

{ #category : 'Not categorized' }
AIChatUserMessage >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' message: '.
	message storeOn: stream.
	stream nextPutAll: ' generatedContents: '.
	generatedContents storeOn: stream.
	stream nextPutAll: ' codeChanges: '.
	codeChanges storeOn: stream.
	stream nextPut: $).
]

{ #category : 'Not categorized' }
AIChatUserMessage >> writeFormattedOn: stream [

	| userQuoteTextBlock |

	userQuoteTextBlock := AIChatTextBlockQuote new.
	self userText textBlocks do: [ :textBlock |
		userQuoteTextBlock addBlock: textBlock ].
	userQuoteTextBlock writeFormattedOn: stream.
	stream newLine.
	
	(self modelText textBlocks reject: [ :block | block isThoughtBlock or: [ block isFunctionCallsBlock ] ])
		do: [ :block | block writeFormattedOn: stream ]
		separatedBy: [ stream newLine ]
]
