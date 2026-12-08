Extension {
	#name : 'AIAddMethodChange'
}

{ #category : 'instance creation' }
AIAddMethodChange class >> fromSavedJSON: jsonObject [

	| applicationNameSymbol |

	applicationNameSymbol := (jsonObject at: 'application') asSymbol.
	^ self
		compile: ((jsonObject at: 'source') asSBString ifNil: [ Error signal: 'Method source contains characters not representable in the current code page' ])
		inClassNamed: (jsonObject at: 'className') asSymbol
		protocols: ((jsonObject at: 'protocols') collect: [ :protocol | protocol asSBString ifNil: [ Error signal: 'Method protocol contains characters not representable in the current code page' ] ])
		application: (System loadedSubApplications detect: [ :loadedApplication | loadedApplication name = applicationNameSymbol ] ifNone: [
			Error signal: ('Application %1 is not loaded' bindWith: applicationNameSymbol) ])
		isPrivate: (jsonObject at: 'isPrivate')
		isClassSide: (jsonObject at: 'isClassSide')
]

{ #category : 'accessing' }
AIAddMethodChange class >> savedJSONType [

	^ 'addMethod'
]

{ #category : 'saving' }
AIAddMethodChange >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'className' put: self changeClassName asString;
		at: 'isClassSide' put: self isMeta;
		at: 'protocols' put: self protocols;
		at: 'source' put: self source;
		at: 'isPrivate' put: self isPrivate;
		at: 'application' put: self application name asString;
		yourself
]
