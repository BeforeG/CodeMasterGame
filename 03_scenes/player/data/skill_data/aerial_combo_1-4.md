--- !u!1 &3160
GameObject:
  serializedVersion: 6
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Component:
  - component: {fileID: 7704}
  - component: {fileID: 9542}
  - component: {fileID: 23453}
  - component: {fileID: 25586}
  m_Layer: 20
  m_Name: AerialMelee1
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
  
  --- !u!4 &7704
Transform:
  serializedVersion: 2
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3160}
  m_LocalRotation: {x: -0, y: -0, z: -0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 9071}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
  
--- !u!60 &9542
PolygonCollider2D:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3160}
  m_Enabled: 0
  m_Density: 1
  m_Material: {fileID: 0}
  m_IncludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_ExcludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_LayerOverridePriority: 0
  m_ForceSendLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ForceReceiveLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ContactCaptureLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_CallbackLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_IsTrigger: 1
  m_UsedByEffector: 0
  m_UsedByComposite: 0
  m_Offset: {x: 0, y: 0}
  m_SpriteTilingProperty:
	border: {x: 0, y: 0, z: 0, w: 0}
	pivot: {x: 0, y: 0}
	oldSize: {x: 0, y: 0}
	newSize: {x: 0, y: 0}
	adaptiveTilingThreshold: 0
	drawMode: 0
	adaptiveTiling: 0
  m_AutoTiling: 0
  m_Points:
	m_Paths:
	- - {x: 36.621666, y: 5.254532}
	  - {x: 26.281954, y: -0.32079935}
	  - {x: 9.4705305, y: -0.30250788}
	  - {x: -4.306491, y: 11.764472}
	  - {x: -10.297138, y: 43.313534}
	  - {x: -3.9578085, y: 50.83813}
	  - {x: 10.534744, y: 51.658665}
	  - {x: 23.358292, y: 49.572124}
	  - {x: 34.248684, y: 44.599136}
	  - {x: 41.878796, y: 35.7505}
	  - {x: 44.102642, y: 27.11494}
	  - {x: 43.12517, y: 12.606908}
  m_UseDelaunayMesh: 0
  
--- !u!114 &23453
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3160}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 8d6c4962bfc49f22b67d14834c53f654, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  canHitBeacons: 0
  dealAttachedHitAutomatically: 1
  startDetectingAutomatically: 0
  catcher: 0
  extraGraceIfPerfectBlockedRecently: 0
  delayBeforeAutoDetect: 0
  hitContinuously: 0
  callOnAppliedHitOnlyOnce: 0
  hitByTicks: 0
  tickDuration: 0
  hitDealer: {fileID: 23449}
  faction: 0
  onAppliedHit:
	_PersistentCalls: []
  onPerfectBlockedHit:
	_PersistentCalls: []
  onActivated:
	_PersistentCalls:
	- _Target: {fileID: 23449}
	  _MethodName: SendAttackedEvent
	  _PersistentArguments: []
	- _Target: {fileID: 21452}
	  _MethodName: Play
	  _PersistentArguments: []
  onDeactivated:
	_PersistentCalls: []
  targetLayers:
	serializedVersion: 2
	m_Bits: 656385
	
--- !u!114 &25586
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3160}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 369b3524a4af069567a6919d646ed3f9, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  weaponID: 0
  damage: 5
  poiseDamageMultiplier: 1
  knockback: {x: 50, y: 15}
  knockbackProximityMultiplier: 0
  knockbackProximityMaxDistance: 50
  type: 0
  knockbackType: 0
  stunType: 0
  doesntCauseGracePeriod: 0
  isShockwave: 0
  spearHit: 0
  sourceFacingDirectionIsHitDirection: 1
  gracePeriodMulti: 1
  bypassGracePeriod: 0
  isSpell: 0
  poisonous: 0
  poisonChance: 1
  isBlink: 0
  
  
  
  
  
  
  
  
  
  
  --- !u!1 &3156
GameObject:
  serializedVersion: 6
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Component:
  - component: {fileID: 7688}
  - component: {fileID: 9543}
  - component: {fileID: 23446}
  - component: {fileID: 25403}
  m_Layer: 20
  m_Name: AerialMelee2
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
  
--- !u!4 &7688
Transform:
  serializedVersion: 2
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3156}
  m_LocalRotation: {x: -0, y: -0, z: -0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 9071}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
  
--- !u!60 &9543
PolygonCollider2D:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3156}
  m_Enabled: 0
  m_Density: 1
  m_Material: {fileID: 0}
  m_IncludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_ExcludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_LayerOverridePriority: 0
  m_ForceSendLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ForceReceiveLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ContactCaptureLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_CallbackLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_IsTrigger: 1
  m_UsedByEffector: 0
  m_UsedByComposite: 0
  m_Offset: {x: 0, y: 0}
  m_SpriteTilingProperty:
	border: {x: 0, y: 0, z: 0, w: 0}
	pivot: {x: 0, y: 0}
	oldSize: {x: 0, y: 0}
	newSize: {x: 0, y: 0}
	adaptiveTilingThreshold: 0
	drawMode: 0
	adaptiveTiling: 0
  m_AutoTiling: 0
  m_Points:
	m_Paths:
	- - {x: 39.34838, y: 7.45116}
	  - {x: 24.89408, y: 5.7538624}
	  - {x: 4.360811, y: 8.91387}
	  - {x: -4.195801, y: 18.531311}
	  - {x: -4.1586933, y: 35.753746}
	  - {x: 22.79895, y: 36.675446}
	  - {x: 40.824642, y: 34.15505}
	  - {x: 51.64612, y: 24.321564}
	  - {x: 51.670597, y: 18.702589}
	  - {x: 49.679527, y: 13.20092}
  m_UseDelaunayMesh: 0
  
  
--- !u!114 &23446
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3156}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 8d6c4962bfc49f22b67d14834c53f654, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  canHitBeacons: 0
  dealAttachedHitAutomatically: 1
  startDetectingAutomatically: 0
  catcher: 0
  extraGraceIfPerfectBlockedRecently: 0
  delayBeforeAutoDetect: 0
  hitContinuously: 0
  callOnAppliedHitOnlyOnce: 0
  hitByTicks: 0
  tickDuration: 0
  hitDealer: {fileID: 23449}
  faction: 0
  onAppliedHit:
	_PersistentCalls: []
  onPerfectBlockedHit:
	_PersistentCalls: []
  onActivated:
	_PersistentCalls:
	- _Target: {fileID: 23449}
	  _MethodName: SendAttackedEvent
	  _PersistentArguments: []
	- _Target: {fileID: 19937}
	  _MethodName: Play
	  _PersistentArguments: []
  onDeactivated:
	_PersistentCalls: []
  targetLayers:
	serializedVersion: 2
	m_Bits: 656385
	
--- !u!114 &25403
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3156}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 369b3524a4af069567a6919d646ed3f9, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  weaponID: 0
  damage: 4
  poiseDamageMultiplier: 1
  knockback: {x: 50, y: 15}
  knockbackProximityMultiplier: 0
  knockbackProximityMaxDistance: 50
  type: 0
  knockbackType: 0
  stunType: 0
  doesntCauseGracePeriod: 0
  isShockwave: 0
  spearHit: 0
  sourceFacingDirectionIsHitDirection: 1
  gracePeriodMulti: 1
  bypassGracePeriod: 0
  isSpell: 0
  poisonous: 0
  poisonChance: 1
  isBlink: 0
  
  
  
  
  
  
  
  

  
  --- !u!1 &3161
GameObject:
  serializedVersion: 6
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Component:
  - component: {fileID: 7689}
  - component: {fileID: 9548}
  - component: {fileID: 23462}
  - component: {fileID: 22933}
  m_Layer: 20
  m_Name: AerialMelee3
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
  
--- !u!4 &7689
Transform:
  serializedVersion: 2
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3161}
  m_LocalRotation: {x: -0, y: -0, z: -0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 9071}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
  
--- !u!60 &9548
PolygonCollider2D:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3161}
  m_Enabled: 0
  m_Density: 1
  m_Material: {fileID: 0}
  m_IncludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_ExcludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_LayerOverridePriority: 0
  m_ForceSendLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ForceReceiveLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ContactCaptureLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_CallbackLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_IsTrigger: 1
  m_UsedByEffector: 0
  m_UsedByComposite: 0
  m_Offset: {x: 0, y: 0}
  m_SpriteTilingProperty:
	border: {x: 0, y: 0, z: 0, w: 0}
	pivot: {x: 0, y: 0}
	oldSize: {x: 0, y: 0}
	newSize: {x: 0, y: 0}
	adaptiveTilingThreshold: 0
	drawMode: 0
	adaptiveTiling: 0
  m_AutoTiling: 0
  m_Points:
	m_Paths:
	- - {x: 0.10933924, y: 43.174706}
	  - {x: 11.680065, y: 41.957073}
	  - {x: 26.659819, y: 37.204544}
	  - {x: 39.59717, y: 26.48746}
	  - {x: 46.41803, y: 10.041796}
	  - {x: 46.29476, y: 4.9768906}
	  - {x: 44.625027, y: 2.09297}
	  - {x: 20.461859, y: 1.8125815}
	  - {x: -3.6215515, y: 10.476997}
	  - {x: -4.797364, y: 36.602097}
  m_UseDelaunayMesh: 0
  
--- !u!114 &23462
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3161}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 8d6c4962bfc49f22b67d14834c53f654, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  canHitBeacons: 0
  dealAttachedHitAutomatically: 1
  startDetectingAutomatically: 0
  catcher: 0
  extraGraceIfPerfectBlockedRecently: 0
  delayBeforeAutoDetect: 0
  hitContinuously: 0
  callOnAppliedHitOnlyOnce: 0
  hitByTicks: 0
  tickDuration: 0
  hitDealer: {fileID: 23449}
  faction: 0
  onAppliedHit:
	_PersistentCalls: []
  onPerfectBlockedHit:
	_PersistentCalls: []
  onActivated:
	_PersistentCalls:
	- _Target: {fileID: 23449}
	  _MethodName: SendAttackedEvent
	  _PersistentArguments: []
	- _Target: {fileID: 21452}
	  _MethodName: Play
	  _PersistentArguments: []
  onDeactivated:
	_PersistentCalls: []
  targetLayers:
	serializedVersion: 2
	m_Bits: 656385
	
	
--- !u!114 &22933
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 3161}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 369b3524a4af069567a6919d646ed3f9, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  weaponID: 0
  damage: 5
  poiseDamageMultiplier: 1
  knockback: {x: 50, y: 20}
  knockbackProximityMultiplier: 0
  knockbackProximityMaxDistance: 50
  type: 0
  knockbackType: 0
  stunType: 0
  doesntCauseGracePeriod: 0
  isShockwave: 0
  spearHit: 0
  sourceFacingDirectionIsHitDirection: 1
  gracePeriodMulti: 1
  bypassGracePeriod: 0
  isSpell: 0
  poisonous: 0
  poisonChance: 1
  isBlink: 0
	
	
--- !u!1 &1338
GameObject:
  serializedVersion: 6
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Component:
  - component: {fileID: 8440}
  - component: {fileID: 9594}
  - component: {fileID: 26363}
  - component: {fileID: 20356}
  m_Layer: 20
  m_Name: AerialMelee4
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
  
 --- !u!4 &8440
Transform:
  serializedVersion: 2
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 1338}
  m_LocalRotation: {x: -0, y: -0, z: -0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 9071}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
  
--- !u!60 &9594
PolygonCollider2D:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 1338}
  m_Enabled: 0
  m_Density: 1
  m_Material: {fileID: 0}
  m_IncludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_ExcludeLayers:
	serializedVersion: 2
	m_Bits: 0
  m_LayerOverridePriority: 0
  m_ForceSendLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ForceReceiveLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_ContactCaptureLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_CallbackLayers:
	serializedVersion: 2
	m_Bits: 4294967295
  m_IsTrigger: 1
  m_UsedByEffector: 0
  m_UsedByComposite: 0
  m_Offset: {x: 0, y: 0}
  m_SpriteTilingProperty:
	border: {x: 0, y: 0, z: 0, w: 0}
	pivot: {x: 0, y: 0}
	oldSize: {x: 0, y: 0}
	newSize: {x: 0, y: 0}
	adaptiveTilingThreshold: 0
	drawMode: 0
	adaptiveTiling: 0
  m_AutoTiling: 0
  m_Points:
	m_Paths:
	- - {x: -7.416992, y: 38.211548}
	  - {x: 3.2163086, y: 48.400787}
	  - {x: 13.700683, y: 49.54413}
	  - {x: 30.059813, y: 48.005432}
	  - {x: 42.091553, y: 41.64331}
	  - {x: 47.754395, y: 33.02362}
	  - {x: 47.95549, y: 15.501738}
	  - {x: 39.574078, y: 4.8231826}
	  - {x: 21.622608, y: 0.25849944}
	  - {x: 9.141366, y: 0.9948399}
	  - {x: 0.384521, y: 3.858064}
	  - {x: -7.5358887, y: 11.822206}
	  - {x: -10.854492, y: 25.433443}
  m_UseDelaunayMesh: 0


--- !u!114 &26363
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 1338}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 8d6c4962bfc49f22b67d14834c53f654, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  canHitBeacons: 0
  dealAttachedHitAutomatically: 1
  startDetectingAutomatically: 0
  catcher: 0
  extraGraceIfPerfectBlockedRecently: 0
  delayBeforeAutoDetect: 0
  hitContinuously: 0
  callOnAppliedHitOnlyOnce: 0
  hitByTicks: 0
  tickDuration: 0
  hitDealer: {fileID: 23449}
  faction: 0
  onAppliedHit:
	_PersistentCalls: []
  onPerfectBlockedHit:
	_PersistentCalls: []
  onActivated:
	_PersistentCalls:
	- _Target: {fileID: 23449}
	  _MethodName: SendAttackedEvent
	  _PersistentArguments: []
	- _Target: {fileID: 25439}
	  _MethodName: Play
	  _PersistentArguments: []
  onDeactivated:
	_PersistentCalls: []
  targetLayers:
	serializedVersion: 2
	m_Bits: 656385

--- !u!114 &20356
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 1338}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 369b3524a4af069567a6919d646ed3f9, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  weaponID: 0
  damage: 7
  poiseDamageMultiplier: 1
  knockback: {x: 350, y: -52}
  knockbackProximityMultiplier: 0.75
  knockbackProximityMaxDistance: 50
  type: 0
  knockbackType: 0
  stunType: 0
  doesntCauseGracePeriod: 0
  isShockwave: 0
  spearHit: 0
  sourceFacingDirectionIsHitDirection: 1
  gracePeriodMulti: 1
  bypassGracePeriod: 0
  isSpell: 0
  poisonous: 0
  poisonChance: 1
  isBlink: 0
