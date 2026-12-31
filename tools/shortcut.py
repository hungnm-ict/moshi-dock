# Phím tắt "Moshi Dock Ghi âm": có đầu vào thì Voice Memos bắt đầu ghi, không có thì dừng.
# Chỉ dùng lệnh công khai; Shortcuts từ chối lệnh nội bộ như RCImportRecording (isDiscoverable = false).
import plistlib,uuid
def u(): return str(uuid.uuid4()).upper()
def memo(i): return dict(WFWorkflowActionIdentifier="com.apple.VoiceMemos."+i,WFWorkflowActionParameters=dict(UUID=u(),AppIntentDescriptor=dict(TeamIdentifier="0000000000",BundleIdentifier="com.apple.VoiceMemos",Name="Voice Memos",AppIntentIdentifier=i)))
g=u()
def cond(mode,**k): return dict(WFWorkflowActionIdentifier="is.workflow.actions.conditional",WFWorkflowActionParameters=dict(GroupingIdentifier=g,WFControlFlowMode=mode,**k))
have=dict(WFCondition=100,WFInput=dict(Type="Variable",Variable=dict(Value=dict(Type="ExtensionInput"),WFSerializationType="WFTextTokenAttachment")))
d=dict(WFWorkflowActions=[cond(0,**have),memo("RecordVoiceMemoIntent"),cond(1),memo("StopRecording"),cond(2,UUID=u())],
 WFWorkflowClientVersion="4000",WFWorkflowHasOutputFallback=False,WFWorkflowHasShortcutInputVariables=True,
 WFWorkflowIcon=dict(WFWorkflowIconGlyphNumber=59692,WFWorkflowIconStartColor=4282601983),WFWorkflowImportQuestions=[],
 WFWorkflowInputContentItemClasses=["WFStringContentItem","WFGenericFileContentItem"],WFWorkflowMinimumClientVersion=900,WFWorkflowMinimumClientVersionString="900",
 WFWorkflowOutputContentItemClasses=[],WFWorkflowTypes=[])
plistlib.dump(d,open('Assets/shortcut/nhap-ghi-am.shortcut','wb'),fmt=plistlib.FMT_BINARY)
