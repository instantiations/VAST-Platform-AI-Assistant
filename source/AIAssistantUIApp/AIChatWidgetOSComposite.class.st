Class {
	#name : 'AIChatWidgetOSComposite',
	#superclass : 'OSComposite',
	#category : 'AIAssistantUIApp'
}

{ #category : 'CW-Internal',
  #vaVisibility : 'private' }
AIChatWidgetOSComposite >> createScrollBars [

	(self hasVScroll and: [ vScroll isNil ]) ifTrue: [
		self vScroll: (AIChatWidgetOSScrollBar withStyle: OSxVSCROLL) ].
	^ super createScrollBars
]
