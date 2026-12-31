Class {
	#name : 'AIChatTextElementColor',
	#superclass : 'AIAbstractChatTextElement',
	#instVars : [
		'color',
		'element'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Instantiation' }
AIChatTextElementColor class >> color: color element: element [

	^ self basicNew initializeWithColor: color element: element
]

{ #category : 'Comparing' }
AIChatTextElementColor >> = object [

	^ self class = object class and: [ self color = object color and: [ self element = object element ] ]
]

{ #category : 'Accessing' }
AIChatTextElementColor >> color [

	^ color
]

{ #category : 'Drawing' }
AIChatTextElementColor >> drawOnChatWidget: chatWidget dc: dc [

	^ chatWidget drawTextElementColor: self dc: dc
]

{ #category : 'Accessing' }
AIChatTextElementColor >> element [

	^ element
]

{ #category : 'Initialization' }
AIChatTextElementColor >> initializeWithColor: initialColor element: initialElement [

	self initialize.
	color := initialColor.
	element := initialElement.
]

{ #category : 'Drawing' }
AIChatTextElementColor >> resetLayout [

	self element resetLayout
]

{ #category : 'Writing' }
AIChatTextElementColor >> writeFormattedOn: stream [

	self shouldNotImplement
]
