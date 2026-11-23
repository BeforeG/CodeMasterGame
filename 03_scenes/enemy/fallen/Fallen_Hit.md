--- !u!1 &706
GameObject:
  serializedVersion: 6
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_Component:
  - component: {fileID: 8626}
  - component: {fileID: 25877}
  - component: {fileID: 9520}
  - component: {fileID: 26183}
  m_Layer: 20
  m_Name: MainHit
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1


--- !u!4 &8626
Transform:
  serializedVersion: 2
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 706}
  m_LocalRotation: {x: -0, y: -0, z: -0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 8564}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
  
--- !u!114 &25877
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 706}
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
  hitDealer: {fileID: 22246}
  faction: 1
  onAppliedHit:
    _PersistentCalls: []
  onPerfectBlockedHit:
    _PersistentCalls: []
  onActivated:
    _PersistentCalls: []
  onDeactivated:
    _PersistentCalls: []
  targetLayers:
    serializedVersion: 2
    m_Bits: 755201

--- !u!60 &9520
PolygonCollider2D:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 706}
  m_Enabled: 1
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
    - - {x: 53.954884, y: 27.047077}
      - {x: 46.33001, y: 34.79793}
      - {x: 19.47718, y: 36.97181}
      - {x: -7.0526733, y: 33.301697}
      - {x: -25.584106, y: 23.111053}
      - {x: -29.286438, y: 14.009796}
      - {x: -27.777466, y: 7.980438}
      - {x: -0.2296009, y: 15.994566}
      - {x: 22.876587, y: 7.703766}
      - {x: 46.2472, y: 16.937439}
  m_UseDelaunayMesh: 0


--- !u!114 &26183
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 706}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: 369b3524a4af069567a6919d646ed3f9, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  weaponID: 0
  damage: 1
  poiseDamageMultiplier: 1
  knockback: {x: 250, y: 80}
  knockbackProximityMultiplier: 0.5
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
  
