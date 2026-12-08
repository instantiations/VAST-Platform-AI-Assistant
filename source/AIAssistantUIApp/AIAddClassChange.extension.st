Extension {
	#name : 'AIAddClassChange'
}

{ #category : 'Not categorized' }
AIAddClassChange class >> fromSavedJSON: jsonObject [

	| applicationNameSymbol |

	applicationNameSymbol := (jsonObject at: 'application') asSymbol.
	^ self definition: ((jsonObject at: 'definition') asSBString ifNil: [ Error signal: 'Class definition contains characters not representable in the current code page' ])
		application: (System loadedSubApplications detect: [ :loadedApplication | loadedApplication name = applicationNameSymbol ] ifNone: [
			Error signal: ('Application %1 is not loaded' bindWith: applicationNameSymbol) ])
]

{ #category : 'Not categorized' }
AIAddClassChange class >> savedJSONType [

	^ 'addClass'
]

{ #category : 'saving' }
AIAddClassChange >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'definition' put: self definition;
		at: 'application' put: self application name asString;
		yourself
]
