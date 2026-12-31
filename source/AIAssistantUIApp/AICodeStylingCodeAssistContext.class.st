Class {
	#name : 'AICodeStylingCodeAssistContext',
	#superclass : 'StsCodeAssistContext',
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AICodeStylingCodeAssistContext class >> new [

	^ self basicNew initializeOn: nil
]

{ #category : 'Internal - Info Building',
  #vaVisibility : 'private' }
AICodeStylingCodeAssistContext >> isValidContextStateForCompletion [

	self shouldNotImplement
]

{ #category : 'Sc Lexer' }
AICodeStylingCodeAssistContext >> scShouldUseColorSyntax [

	^ true
]

{ #category : 'Internal - Info Building',
  #vaVisibility : 'private' }
AICodeStylingCodeAssistContext >> st80InfoForTopOfSource [

	self shouldNotImplement
]

{ #category : 'Internal - Parse Tree Creation',
  #vaVisibility : 'private' }
AICodeStylingCodeAssistContext >> st80ParseTreeEvaluationClass [

	^ self st80ParseTreeUndefinedEvaluationClass
]

{ #category : 'Accessing' }
AICodeStylingCodeAssistContext >> system [

	^ System
]

{ #category : 'API' }
AICodeStylingCodeAssistContext >> visibleApplicationsForMethodSelector: aMethodSelector [

	self shouldNotImplement
]

{ #category : 'Accessing' }
AICodeStylingCodeAssistContext >> window [

	self shouldNotImplement
]
