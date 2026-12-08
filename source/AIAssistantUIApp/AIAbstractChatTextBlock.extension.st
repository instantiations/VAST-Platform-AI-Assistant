Extension {
	#name : 'AIAbstractChatTextBlock'
}

{ #category : 'Drawing' }
AIAbstractChatTextBlock >> drawOnChatWidget: chatWidget dc: dc [

	self subclassResponsibility
]

{ #category : 'Drawing' }
AIAbstractChatTextBlock >> resetHeight [

	height := nil
]

{ #category : 'Drawing' }
AIAbstractChatTextBlock >> resetLayout [

	self resetHeight.
	self textElement resetLayout
]

{ #category : 'Drawing' }
AIAbstractChatTextBlock >> spacingFactorAfter [

	^ 1 / 2
]

{ #category : 'Drawing' }
AIAbstractChatTextBlock >> spacingFactorBefore [

	^ 1 / 2
]

{ #category : 'Writing' }
AIAbstractChatTextBlock >> writeFormattedOn: stream [

	self subclassResponsibility
]
