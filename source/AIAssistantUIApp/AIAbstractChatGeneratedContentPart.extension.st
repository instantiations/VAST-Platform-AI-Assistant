Extension {
	#name : 'AIAbstractChatGeneratedContentPart'
}

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart class >> fromSavedJSON: jsonObject [

	| type |

	type := jsonObject at: 'type'.
	self subclasses do: [ :subclass |
		subclass savedJSONType = type ifTrue: [
			^ subclass fromSavedJSON: jsonObject ] ].
	Error signal: ('Unrecognized type of content part: %1' bindWith: type printString)
]

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart class >> savedJSONType [

	self subclassResponsibility
]

{ #category : 'Not categorized' }
AIAbstractChatGeneratedContentPart >> savedJSON [

	self subclassResponsibility
]
