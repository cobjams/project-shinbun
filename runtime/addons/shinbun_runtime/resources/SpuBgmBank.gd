@tool
class_name SpuBgmBank
extends Resource
## Self-contained PS1 SPU wavetable BGM bank for real-time sequenced playback.
## Holds decoded mono 16-bit PCM waveforms, loop points, VAB program/tone tables,
## and sorted sequence note events so tempo changes alter only the sequencer clock
## without pitch-bending or FFT time-stretching artifacts.

@export var bgm_id: int = 0
@export var bpm: float = 120.0
@export var ppqn: int = 480
@export var duration_sec: float = 0.0
@export var loop_start_sec: float = -1.0
@export var loop_end_sec: float = -1.0
@export var norm_gain: float = 1.0
@export var vags: Dictionary = {}
@export var programs: Dictionary = {}
@export var events: Array = []
@export var pcm_b64: String = ""
