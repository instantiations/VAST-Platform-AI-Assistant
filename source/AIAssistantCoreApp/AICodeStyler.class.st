Class {
	#name : 'AICodeStyler',
	#superclass : 'Object',
	#category : 'AIAssistantCoreApp'
}

{ #category : 'Accessing' }
AICodeStyler >> colors [

	^ #()
]

{ #category : 'Styling' }
AICodeStyler >> textElementForCodeBlock: textBlock [

	^ AIChatTextElementString string: textBlock code
]
