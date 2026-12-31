Class {
	#name : 'AICodeStylingAttributes',
	#superclass : 'Object',
	#instVars : [
		'color',
		'isBold',
		'isItalic'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AICodeStylingAttributes class >> color: color isBold: isBold isItalic: isItalic [

	^ self basicNew initializeWithColor: color isBold: isBold isItalic: isItalic
]

{ #category : 'Comparing' }
AICodeStylingAttributes >> = object [

	^ self class = object class and: [ color = object color and: [ isBold = object isBold and: [ isItalic = object isItalic ] ] ]
]

{ #category : 'Accessing' }
AICodeStylingAttributes >> color [

	^ color
]

{ #category : 'Comparing' }
AICodeStylingAttributes >> hash [

	^ color hash + isBold hash + isItalic hash
]

{ #category : 'Initialization' }
AICodeStylingAttributes >> initializeWithColor: initialColor isBold: initialIsBold isItalic: initialIsItalic [

	self initialize.
	color := initialColor.
	isBold := initialIsBold.
	isItalic := initialIsItalic
]

{ #category : 'Testing' }
AICodeStylingAttributes >> isBold [

	^ isBold
]

{ #category : 'Testing' }
AICodeStylingAttributes >> isItalic [

	^ isItalic
]

{ #category : 'Styling' }
AICodeStylingAttributes >> textElementWithString: string [

	| textElement |

	textElement := AIChatTextElementString string: string.
	color ifNotNil: [
		textElement := AIChatTextElementColor color: color element: textElement ].
	isBold ifTrue: [
		textElement := AIChatTextElementEmphasis isStrong: true element: textElement ].
	isItalic ifTrue: [
		textElement := AIChatTextElementEmphasis isStrong: false element: textElement ].
	^ textElement
]
