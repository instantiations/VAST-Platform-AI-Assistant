Class {
	#name : 'AIChatWidgetOSScrollBar',
	#superclass : 'OSScrollBar',
	#category : 'AIAssistantUIApp'
}

{ #category : 'CW-Internal',
  #vaVisibility : 'private' }
AIChatWidgetOSScrollBar >> wmScroll: wParam with: lParam [

	| code hwnd fnBar scrollInfoStruct |
	
	code := wParam bitAnd: 16rFFFF.
	(code == SbThumbtrack or: [ code == SbThumbposition ]) ifFalse: [
		^ super wmScroll: wParam with: lParam ].
	hwnd := self hwndScrollBar.
	fnBar := self scrollBarType.
	(scrollInfoStruct := OSScrollinfo new)
		cbSize: OSScrollinfo fixedSize;
		fMask: SifTrackpos.
	hwnd
		getScrollInfo: fnBar lpsi: scrollInfoStruct;
		setScrollPos: fnBar nPos: (value := scrollInfoStruct nTrackPos) fRepaint: true.
	^ self sendEvent: (code == SbThumbtrack ifTrue: [ OSxDrag ] ifFalse: [ OSxPosition ])
]
