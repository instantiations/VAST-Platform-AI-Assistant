Extension {
	#name : 'AIChatGeneratedContentPartText'
}

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText class >> fromSavedJSON: jsonObject [

	^ self
		string: (jsonObject at: 'string')
		thought: (jsonObject at: 'thought')
		thoughtSignature: (jsonObject at: 'thoughtSignature')
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText class >> savedJSONType [

	^ 'text'
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText >> savedJSON [

	^ EsOrderedDictionary new
		at: 'type' put: self class savedJSONType;
		at: 'string' put: string;
		at: 'thought' put: thought;
		at: 'thoughtSignature' put: thoughtSignature;
		yourself
]

{ #category : 'Not categorized' }
AIChatGeneratedContentPartText >> storeOn: stream [

	stream nextPut: $(.
	self class storeOn: stream.
	stream nextPutAll: ' string: '.
	string storeOn: stream.
	stream nextPutAll: ' thought: '.
	thought storeOn: stream.
	stream nextPutAll: ' thoughtSignature: '.
	thoughtSignature storeOn: stream.
	stream nextPut: $).
]
