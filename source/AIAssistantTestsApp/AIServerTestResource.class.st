Class {
	#name : 'AIServerTestResource',
	#superclass : 'TestResource',
	#instVars : [
		'server',
		'receivedRequests',
		'rateLimitEndDateTime',
		'responseObjectsSequenceGeminiAPI',
		'responseObjectsSequenceResponsesAPI'
	],
	#category : 'AIAssistantTestsApp'
}

{ #category : 'Not categorized' }
AIServerTestResource >> rateLimitUntil: dateAndTime [

	rateLimitEndDateTime := dateAndTime
]

{ #category : 'Not categorized' }
AIServerTestResource >> receivedRequests [

	^ receivedRequests
]

{ #category : 'Not categorized' }
AIServerTestResource >> reset [

	receivedRequests := OrderedCollection new.
	rateLimitEndDateTime := nil.
	responseObjectsSequenceGeminiAPI := OrderedCollection new.
	responseObjectsSequenceResponsesAPI := OrderedCollection new.
]

{ #category : 'Not categorized' }
AIServerTestResource >> responseObjectsGeminiAPI: newResponseObjects [

	self responseObjectsSequenceGeminiAPI: { newResponseObjects }
]

{ #category : 'Not categorized' }
AIServerTestResource >> responseObjectsResponsesAPI: newResponseObjects [

	self responseObjectsSequenceResponsesAPI: { newResponseObjects }
]

{ #category : 'Not categorized' }
AIServerTestResource >> responseObjectsSequenceGeminiAPI: newResponseObjectsSequence [

	responseObjectsSequenceGeminiAPI := OrderedCollection withAll: newResponseObjectsSequence
]

{ #category : 'Not categorized' }
AIServerTestResource >> responseObjectsSequenceResponsesAPI: newResponseObjectsSequence [

	responseObjectsSequenceResponsesAPI := OrderedCollection withAll: newResponseObjectsSequence
]

{ #category : 'Not categorized' }
AIServerTestResource >> setUp [

	| handler invocationHandlerOrError serverOrError |

	super setUp.
	self reset.
	handler := DirectedMessage
		receiver: [ :request :response |
			| rateLimitRemainingSeconds responseHeader responseContents |
			receivedRequests add: request.
			rateLimitEndDateTime ifNotNil: [
				| now |
				rateLimitEndDateTime > (now := DateAndTime now)
					ifTrue: [ rateLimitRemainingSeconds := (rateLimitEndDateTime - now) asSeconds ]
					ifFalse: [ rateLimitEndDateTime := nil ] ].
			(responseHeader := (SstHttpResponseHeader status: (rateLimitRemainingSeconds ifNil: [ SstHttpConstants::HttpOk ] ifNotNil: [ '429 Too Many Requests' ])))
				version: SstHttpConstants::HttpVersion11.
			responseContents := ''.
			(request header url includesSubstring: 'MockGeminiAPI') ifTrue: [
				responseContents := NeoJSONWriter toString: (rateLimitRemainingSeconds ifNil: [ responseObjectsSequenceGeminiAPI removeFirst ] ifNotNil: [
					{ EsOrderedDictionary with: 'error' -> (EsOrderedDictionary with: 'code' -> 429 with: 'message' -> 'Rate limit exceeded' with: 'details' -> {
						EsOrderedDictionary with: '@type' -> 'type.googleapis.com/google.rpc.RetryInfo'
							with: 'retryDelay' -> (((rateLimitRemainingSeconds * 10) ceiling / 10) asScaledDecimal asString , 's') }) } ]) ].
			(request header url includesSubstring: 'MockResponsesAPI') ifTrue: [
				rateLimitRemainingSeconds ifNil: [
					responseContents := String streamContents: [ :stream |
						responseObjectsSequenceResponsesAPI removeFirst do: [ :responseObject |
							stream nextPutAll: 'data: '; nextPutAll: (NeoJSONWriter toString: responseObject);
								nextPutAll: String crlf; nextPutAll: String crlf ] ]
				] ifNotNil: [
					responseHeader retryAfter: rateLimitRemainingSeconds ceiling asString ] ].
			response
				header: responseHeader;
				contents: responseContents asUtf8Bytes;
				yourself ]
		selector: #value:value:.
	server := SstBasicServer new.
	(invocationHandlerOrError := server addHandlerUrl: 'http://:9988') isSstError 
		ifTrue: [ invocationHandlerOrError raise ].
	server requestHandler: handler.
	(serverOrError := server startUp) isSstError
		ifTrue: [ serverOrError raise ].
]

{ #category : 'Not categorized' }
AIServerTestResource >> tearDown [

	server ifNotNil: [
		server shutDown ].
	super tearDown.
]
