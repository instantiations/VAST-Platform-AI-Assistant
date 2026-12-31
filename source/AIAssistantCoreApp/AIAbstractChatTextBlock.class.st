Class {
	#name : 'AIAbstractChatTextBlock',
	#superclass : 'Object',
	#instVars : [
		'height'
	],
	#category : 'AIAssistantCoreApp'
}

{ #category : 'Copying' }
AIAbstractChatTextBlock >> copyStateFrom: anotherTextBlock [
	"Copy any state from another block into self"
]

{ #category : 'Accessing' }
AIAbstractChatTextBlock >> height [

	^ height
]

{ #category : 'Accessing' }
AIAbstractChatTextBlock >> height: newHeight [

	height := newHeight
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isCodeBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isCodeChangesBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isFunctionCallsBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isFunctionResponseBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isHeadingBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isListItemBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isNumberedListItemBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isQuoteBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isSequenceBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isTextBlock [

	^ false
]

{ #category : 'Testing' }
AIAbstractChatTextBlock >> isThoughtBlock [

	^ false
]

{ #category : 'Styling' }
AIAbstractChatTextBlock >> styleCodeBlocks: codeStyler [

	self subclassResponsibility
]

{ #category : 'Accessing' }
AIAbstractChatTextBlock >> textElement [

	self subclassResponsibility
]
