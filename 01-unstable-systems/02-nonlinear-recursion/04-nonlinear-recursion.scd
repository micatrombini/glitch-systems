// ============================================================
// subFilterSwitchRhythmic
// Tempo-Locked Spectral Switching / Pulsating Glitch System
//
// Architecture:
// - Tempo-locked A/B state switching (Impulse + PulseDivider).
// - Pink and white noise source.
// - Two parallel band-pass filter stages.
// - Independent sine-wave sub-bass oscillator with frequency glide.
// - Beat-quantized stereo feedback delay.
// - Independent stereo feedback paths.
// - Pulse-synchronized transition ducking.
// - Parallel clean and clipped signal processing.
// - Stereo mixing, reverberation and output limiting.
// ============================================================

(
SynthDef(\subFilterSwitchRhythmic, {
    |out = 0, amp = 0.5, density = 0.6,
     subLevel = 0.55, subFreq = 40, reverbMix = 0.32,
     roomSize = 0.86, damp = 0.45, distAmt = 0.35,
     tempo = 120, div = 4, swing = 0.0,
     fbAmt = 0.5, delayDiv = 3, noiseAmt = 0.8, bufnum = 0|

    var clock, pulse, toggle;
    var regimeA, regimeB, transition, lagTime;
    var noiseSrc, bpfA, bpfB;
    var switched, switchedLag;
    var sub, subGlide, subEnv, subDuck;
    var delayLine, fb, delaySig, delayMix;
    var glitchL, glitchR;
    var cleanL, cleanR;
    var clippedL, clippedR;
    var dryL, dryR, wet, signal;
    var saturation, reverbAmount;
    var beatDur, delayDur;

    // --------------------------------------------------------
    // 01. TEMPO-LOCKED STATE SWITCHING
    // --------------------------------------------------------

    beatDur = 60 / tempo.clip(20, 300);

    clock = Impulse.kr(
        (tempo.clip(20, 300) / 60) * div.clip(1, 16)
    );

    pulse = PulseDivider.kr(
        clock,
        2,
        0
    );

    toggle = ToggleFF.kr(pulse + (swing * 0.001));

    regimeA = Lag.kr(toggle, 0.06);
    regimeB = 1 - regimeA;

    transition = Trig1.kr(pulse, 0.05);

    lagTime = 0.05 + (regimeB * 0.2);

    // --------------------------------------------------------
    // 02. NOISE SOURCE
    // --------------------------------------------------------

    noiseSrc = PinkNoise.ar(0.8)
        + WhiteNoise.ar(0.2);

    // --------------------------------------------------------
    // 03. PARALLEL BAND-PASS FILTERS
    // --------------------------------------------------------

    bpfA = BPF.ar(noiseSrc, 480, 0.22);
    bpfB = BPF.ar(noiseSrc, 2400, 0.36);

    // --------------------------------------------------------
    // 04. SPECTRAL STATE SWITCHING
    // --------------------------------------------------------

    switchedLag = Lag.kr(regimeA, lagTime);

    switched = (bpfA * switchedLag)
             + (bpfB * (1 - switchedLag));

    switched = switched * 1.9;

    switched = switched
        * LFNoise2.kr(0.12 + (density.clip(0, 1) * 0.2)).range(0.5, 1.0)
        * noiseAmt.clip(0, 1.5);

    // --------------------------------------------------------
    // 05. SUB-BASS OSCILLATOR
    // --------------------------------------------------------

    subGlide = Lag.kr(
        subFreq.clip(20, 80) * (1 + (regimeB * 0.3)),
        0.2
    );

    sub = SinOsc.ar(subGlide);
    sub = LPF.ar(sub, 70 + (regimeB * 40));

    subEnv = LFNoise2.kr(0.05).range(0.6, 1.0);
    sub = sub * subEnv * subLevel.clip(0, 1);
    sub = sub * regimeA;

    // --------------------------------------------------------
    // 06. PULSE-SYNCHRONIZED DUCKING
    // --------------------------------------------------------

    subDuck = 1 - (
        Decay2.kr(transition, 0.008, 0.22) * 0.4
    );

    sub = sub * subDuck;

    // --------------------------------------------------------
    // 07. BEAT-QUANTIZED STEREO FEEDBACK DELAY
    // --------------------------------------------------------

    delayDur = beatDur * (1 / delayDiv.clip(1, 8));

    delayLine = DelayC.ar(
        switched,
        0.6,
        Lag.kr(delayDur * (1 + (regimeB * 0.5)), 0.15)
    );

    fb = Lag.kr(
        fbAmt.clip(0, 0.75) * (0.6 + (regimeB * 0.3)),
        0.25
    ).clip(0, 0.8);

    delaySig = LocalIn.ar(2);

    delaySig = [
        delayLine + (delaySig[0] * fb),
        DelayC.ar(delayLine, 0.05, delayDur * 0.25)
            + (delaySig[1] * fb)
    ];

    delaySig = delaySig.tanh;
    LocalOut.ar(delaySig);

    delayMix = delaySig * (0.35 + (regimeB * 0.3));

    // --------------------------------------------------------
    // 08. STEREO SIGNAL SUMMING
    // --------------------------------------------------------

    glitchL = switched + delayMix[0];
    glitchR = switched + delayMix[1];

    // --------------------------------------------------------
    // 09. PARALLEL SATURATION
    // --------------------------------------------------------

    saturation = distAmt.clip(0, 1);

    cleanL = glitchL * (1 - (regimeB * saturation * 0.35));
    cleanR = glitchR * (1 - (regimeB * saturation * 0.35));

    clippedL = (glitchL * (1 + (regimeB * saturation * 3))).clip(-0.9, 0.9);
    clippedR = (glitchR * (1 + (regimeB * saturation * 3))).clip(-0.9, 0.9);

    // --------------------------------------------------------
    // 10. STEREO MIXING
    // --------------------------------------------------------

    dryL = sub + cleanL + (clippedL * 0.7);
    dryR = sub + cleanR + (clippedR * 0.7);

    // --------------------------------------------------------
    // 11. REVERBERATION
    // --------------------------------------------------------

    wet = FreeVerb2.ar(
        dryL, dryR, 1.0,
        roomSize.clip(0, 1),
        damp.clip(0, 1)
    );

    wet = LPF.ar(wet, 6500);

    reverbAmount = reverbMix.clip(0, 0.6);

    signal = [
        (dryL * (1 - reverbAmount)) + (wet[0] * reverbAmount * 0.75),
        (dryR * (1 - reverbAmount)) + (wet[1] * reverbAmount * 0.75)
    ];

    // --------------------------------------------------------
    // 12. OUTPUT PROCESSING
    // --------------------------------------------------------

    signal = LeakDC.ar(signal);
    signal = Limiter.ar(signal, 0.95, 0.01);

    Out.ar(out, signal * amp.clip(0, 1));
    ScopeOut2.ar(signal, bufnum);

}).add;
)

s.sync;

(
~scopeBufR = Buffer.alloc(s, 2048, 2);
)

s.sync;

(
~subFilterSwitchRhythmic = Synth(\subFilterSwitchRhythmic, [
    \amp, 0.7,
    \density, 0.6,
    \subLevel, 0.55,
    \subFreq, 40,
    \reverbMix, 0.32,
    \roomSize, 0.86,
    \damp, 0.45,
    \distAmt, 0.35,
    \tempo, 120,
    \div, 4,
    \swing, 0.0,
    \fbAmt, 0.5,
    \delayDiv, 3,
    \noiseAmt, 0.8,
    \bufnum, ~scopeBufR.bufnum
]);
)

// --- Parameter Presets ---

~subFilterSwitchRhythmic.set(\tempo, 90, \div, 2, \swing, 0.05);
~subFilterSwitchRhythmic.set(\tempo, 140, \div, 8, \delayDiv, 4);
~subFilterSwitchRhythmic.set(\delayDiv, 2, \distAmt, 0.6);
~subFilterSwitchRhythmic.set(\subFreq, 32, \subLevel, 0.7);
~subFilterSwitchRhythmic.set(\noiseAmt, 1.0, \density, 0.9);
~subFilterSwitchRhythmic.set(\reverbMix, 0.5, \roomSize, 0.95, \damp, 0.65);