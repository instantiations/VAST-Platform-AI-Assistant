Class {
	#name : 'AIChatWidgetScrolledWindow',
	#superclass : 'CwScrolledWindow',
	#category : 'AIAssistantUIApp'
}

{ #category : 'CW-Internal',
  #vaVisibility : 'private' }
AIChatWidgetScrolledWindow >> osWidgetClass [

	^ AIChatWidgetOSComposite
]
