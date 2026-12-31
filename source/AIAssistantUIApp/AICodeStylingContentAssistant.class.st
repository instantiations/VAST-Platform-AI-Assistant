Class {
	#name : 'AICodeStylingContentAssistant',
	#superclass : 'Object',
	#instVars : [
		'context',
		'textWidget'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AICodeStylingContentAssistant class >> on: editor [

	^ self basicNew initializeWithContext: AICodeStylingCodeAssistContext new textWidget: (AICodeStylingCodeAssistScintillaEditor on: editor)
]

{ #category : 'Accessing' }
AICodeStylingContentAssistant >> context [

	^ context
]

{ #category : 'Initialization' }
AICodeStylingContentAssistant >> initializeWithContext: initialContext textWidget: initialTextWidget [

	self initialize.
	context := initialContext.
	textWidget := initialTextWidget.
]

{ #category : 'Accessing' }
AICodeStylingContentAssistant >> textWidget [

	^ textWidget
]
