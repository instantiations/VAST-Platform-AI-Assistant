Class {
	#name : 'AICodeStylingCodeAssistScintillaEditor',
	#superclass : 'Object',
	#instVars : [
		'scEditor'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AICodeStylingCodeAssistScintillaEditor class >> on: scEditor [

	^ self new initializeWithEditor: scEditor
]

{ #category : 'Initialization' }
AICodeStylingCodeAssistScintillaEditor >> initializeWithEditor: initialSCEditor [

	scEditor := initialSCEditor
]

{ #category : 'Accessing' }
AICodeStylingCodeAssistScintillaEditor >> scEditor [

	^ scEditor
]
