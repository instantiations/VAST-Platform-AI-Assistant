Class {
	#name : 'AIChatWidgetOSDrawingArea',
	#superclass : 'OSComposite',
	#instVars : [
		'lastScrollBarValue',
		'pendingScrollBarValueDelta'
	],
	#category : 'AIAssistantUIApp'
}

{ #category : 'Not categorized',
  #vaVisibility : 'private' }
AIChatWidgetOSDrawingArea >> exposeOSRect: aRect [

	| scale |

	scale := DPIScaler getDeviceScaleFactor: self autoScaleContext.
	super exposeOSRect: (Rectangle left: aRect left right: (aRect right / scale) ceiling * scale
		top: aRect top bottom: (aRect bottom / scale) ceiling * scale)
]

{ #category : 'Not categorized',
  #vaVisibility : 'private' }
AIChatWidgetOSDrawingArea >> extStyle [

	^ super extStyle bitOr: 16r02000000 "WS_EX_COMPOSITED"
]

{ #category : 'Not categorized',
  #vaVisibility : 'private' }
AIChatWidgetOSDrawingArea >> initialize [

	super initialize.
	lastScrollBarValue := nil.
	pendingScrollBarValueDelta := 0.
]

{ #category : 'Not categorized',
  #vaVisibility : 'private' }
AIChatWidgetOSDrawingArea >> wmMousewheel: wParam with: lParam [

	| wPoint scrollLines scrollBar valueDelta targetValue newValue |

	((wPoint := self integerToPoint: wParam) x & (MkShift | MkControl) ~~ 0)
		ifTrue: [ ^ nil ].
	(scrollLines := self getWheelScrollLines) = 0 ifTrue: [ ^ nil ].
	(scrollBar := owner parent verticalScrollBar) ifNil: [ ^ nil ].
	valueDelta := (wPoint y negated / 120) * (scrollLines = Wheelpagescroll ifTrue: [ scrollBar pageIncrement ] ifFalse: [ scrollLines * scrollBar increment ]).
	valueDelta = 0 ifTrue: [ ^ 0 ].
	targetValue := ((scrollBar value + valueDelta + ((scrollBar value = lastScrollBarValue and: [ pendingScrollBarValueDelta sign = valueDelta sign ]) ifTrue: [ pendingScrollBarValueDelta ] ifFalse: [ 0 ]))
		max: scrollBar minimum) min: scrollBar maximum - scrollBar sliderSize.
	newValue := valueDelta > 0 ifTrue: [ targetValue floor ] ifFalse: [ targetValue ceiling ].
	newValue = scrollBar value ifFalse: [
		scrollBar setValue: newValue notify: true ].
	lastScrollBarValue := newValue.
	pendingScrollBarValueDelta := targetValue - newValue.
	^ 0
]

{ #category : 'Not categorized',
  #vaVisibility : 'private' }
AIChatWidgetOSDrawingArea >> wmSize: wParam with: lParam [

	pendingScrollBarValueDelta := 0.
	^ super wmSize: wParam with: lParam
]
