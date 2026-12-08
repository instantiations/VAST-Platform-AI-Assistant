Extension {
	#name : 'RemoveClassChange'
}

{ #category : 'instance creation' }
RemoveClassChange class >> fromSavedJSON: jsonObject [

	^ self removeClassName: (jsonObject at: 'className') asSymbol
]

{ #category : 'accessing' }
RemoveClassChange class >> savedJSONType [

	^ 'removeClass'
]

{ #category : 'saving' }
RemoveClassChange >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'className' put: self changeClassName asString;
		yourself
]
