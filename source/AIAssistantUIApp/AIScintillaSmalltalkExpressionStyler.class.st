Class {
	#name : 'AIScintillaSmalltalkExpressionStyler',
	#superclass : 'StsScintillaSmalltalkExpressionStyler',
	#category : 'AIAssistantUIApp'
}

{ #category : 'Accessing' }
AIScintillaSmalltalkExpressionStyler class >> styleMap [

	| map |

	(map := super styleMap)
		at: SCE_VAST_CHARACTER put: 'Assignment';
		at: SCE_VAST_CLASS put: 'Global';
		at: SCE_VAST_POOL_VAR put: 'Global'.
	{ SCE_VAST_INST_VAR. SCE_VAST_CLASS_VAR. SCE_VAST_CLASS_INST_VAR. SCE_VAST_BINARYMSG. SCE_VAST_BINARYSEL.
		SCE_VAST_POOL. SCE_VAST_KEYWORDSEL. SCE_VAST_ARGDECL. SCE_VAST_ARGREF. SCE_VAST_BLOCKARGDECL.
		SCE_VAST_BLOCKARGREF. SCE_VAST_TEMPDECL. SCE_VAST_TEMPREF. SCE_VAST_UNARYMSG. SCE_VAST_UNARYSEL.
		SCE_VAST_ARRAY. SCE_VAST_BYTEARRAY. SCE_VAST_PRIMITIVE. SCE_VAST_ERROR } do: [ :styleID |
			map at: styleID put: 'ForegroundColor' ].
	^ map
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIScintillaSmalltalkExpressionStyler >> contentFolderClass [

	^ StsScintillaNullContentFolder
]

{ #category : 'Internal',
  #vaVisibility : 'private' }
AIScintillaSmalltalkExpressionStyler >> foldFrom: startPos to: endPos [

	"Do nothing"
]
