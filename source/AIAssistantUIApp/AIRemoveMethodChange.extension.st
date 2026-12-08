Extension {
	#name : 'AIRemoveMethodChange'
}

{ #category : 'instance creation' }
AIRemoveMethodChange class >> fromSavedJSON: jsonObject [

	| applicationNameSymbol |

	applicationNameSymbol := (jsonObject at: 'application') asSymbol.
	^ self
		remove: (jsonObject at: 'selector') asSymbol
		fromNamed: (jsonObject at: 'className') asSymbol
		meta: (jsonObject at: 'isClassSide')
		application: (System loadedSubApplications detect: [ :loadedApplication | loadedApplication name = applicationNameSymbol ] ifNone: [
			Error signal: ('Application %1 is not loaded' bindWith: applicationNameSymbol) ])
]

{ #category : 'accessing' }
AIRemoveMethodChange class >> savedJSONType [

	^ 'removeMethod'
]

{ #category : 'saving' }
AIRemoveMethodChange >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'className' put: self changeClassName asString;
		at: 'isClassSide' put: self isMeta;
		at: 'selector' put: self selector asString;
		at: 'application' put: self application name asString;
		yourself
]
