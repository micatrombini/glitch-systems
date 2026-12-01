// ============================================================
// subFilterSwitchErosion
// Dark Low-Frequency Switching / Saturated Glitch System
//
// Architecture:
// - Tempo-locked A/B state switching (Impulse + PulseDivider).
// - Pink and white noise source.
// - Two parallel band-pass filter stages (low/dark tuning).
// - Independent sine-wave sub-bass oscillator with frequency glide.
// - Beat-quantized stereo feedback delay.
// - Independent stereo feedback paths.
// - Pulse-synchronized transition ducking.
// - Parallel clean and clipped signal processing (heavier drive).
// - Stereo mixing, long dark reverberation and output limiting.
// ============================================================

(
SynthDef(\subFilterSwitchErosion, {
    |out = 0, amp = 0.5, density = 0.5,
     subLevel = 0.7, subFreq = 28, reverbMix = 0.45,
     roomSize = 0.95, damp = 0.7, distAmt = 0.55,
     tempo = 90, div = 3, swing = 0.0,
     fbAmt = 0.65, delayDiv = 2, noiseAmt = 0.9, bufnum = 0|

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

    regimeA = Lag.kr(toggle, 0.09);
    regimeB = 1 - regimeA;

    transition = Trig1.kr(pulse, 0.07);

    lagTime = 0.08 + (regimeB * 0.28);

    // --------------------------------------------------------
    // 02. NOISE SOURCE
    // --------------------------------------------------------

    noiseSrc = PinkNoise.ar(0.9)
        + WhiteNoise.ar(0.1);

    // --------------------------------------------------------
    // 03. PARALLEL BAND-PASS FILTERS (low / dark tuning)
    // --------------------------------------------------------

    bpfA = BPF.ar(noiseSrc, 240, 0.18);
    bpfB = BPF.ar(noiseSrc, 1100, 0.5);

    // --------------------------------------------------------
    // 04. SPECTRAL STATE SWITCHING
    // --------------------------------------------------------

    switchedLag = Lag.kr(regimeA, lagTime);

    switched = (bpfA * switchedLag)
             + (bpfB * (1 - switchedLag));

    switched = switched * 2.4;

    switched = switched
        * LFNoise2.kr(0.06 + (density.clip(0, 1) * 0.15)).range(0.4, 1.0)
        * noiseAmt.clip(0, 1.5);

    // --------------------------------------------------------
    // 05. SUB-BASS OSCILLATOR
    // --------------------------------------------------------

    subGlide = Lag.kr(
        subFreq.clip(20, 80) * (1 + (regimeB * 0.2)),
        0.4
    );

    sub = SinOsc.ar(subGlide);
    sub = LPF.ar(sub, 50 + (regimeB * 25));

    subEnv = LFNoise2.kr(0.03).range(0.7, 1.0);
    sub = sub * subEnv * subLevel.clip(0, 1);
    sub = sub * regimeA;

    // --------------------------------------------------------
    // 06. PULSE-SYNCHRONIZED DUCKING
    // --------------------------------------------------------

    subDuck = 1 - (
        Decay2.kr(transition, 0.02, 0.4) * 0.3
    );

    sub = sub * subDuck;

    // --------------------------------------------------------
    // 07. BEAT-QUANTIZED STEREO FEEDBACK DELAY
    // --------------------------------------------------------

    delayDur = beatDur * (1 / delayDiv.clip(1, 8));

    delayLine = DelayC.ar(
        switched,
        0.8,
        Lag.kr(delayDur * (1 + (regimeB * 0.7)), 0.3)
    );

    fb = Lag.kr(
        fbAmt.clip(0, 0.75) * (0.65 + (regimeB * 0.25)),
        0.4
    ).clip(0, 0.8);

    delaySig = LocalIn.ar(2);

    delaySig = [
        delayLine + (delaySig[0] * fb),
        DelayC.ar(delayLine, 0.08, delayDur * 0.33)
            + (delaySig[1] * fb)
    ];

    delaySig = delaySig.tanh;
    LocalOut.ar(delaySig);

    delayMix = delaySig * (0.4 + (regimeB * 0.35));

    // --------------------------------------------------------
    // 08. STEREO SIGNAL SUMMING
    // --------------------------------------------------------

    glitchL = switched + delayMix[0];
    glitchR = switched + delayMix[1];

    // --------------------------------------------------------
    // 09. PARALLEL SATURATION (heavier drive)
    // --------------------------------------------------------

    saturation = distAmt.clip(0, 1);

    cleanL = glitchL * (1 - (regimeB * saturation * 0.25));
    cleanR = glitchR * (1 - (regimeB * saturation * 0.25));

    clippedL = (glitchL * (1 + (regimeB * saturation * 4))).clip(-0.95, 0.95);
    clippedR = (glitchR * (1 + (regimeB * saturation * 4))).clip(-0.95, 0.95);

    // --------------------------------------------------------
    // 10. STEREO MIXING
    // --------------------------------------------------------

    dryL = sub + cleanL + (clippedL * 0.75);
    dryR = sub + cleanR + (clippedR * 0.75);

    // --------------------------------------------------------
    // 11. REVERBERATION (long, dark)
    // --------------------------------------------------------

    wet = FreeVerb2.ar(
        dryL, dryR, 1.0,
        roomSize.clip(0, 1),
        damp.clip(0, 1)
    );

    wet = LPF.ar(wet, 3500);

    reverbAmount = reverbMix.clip(0, 0.7);

    signal = [
        (dryL * (1 - reverbAmount)) + (wet[0] * reverbAmount * 0.8),
        (dryR * (1 - reverbAmount)) + (wet[1] * reverbAmount * 0.8)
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
~scopeBufE = Buffer.alloc(s, 2048, 2);
)

s.sync;

(
~subFilterSwitchErosion = Synth(\subFilterSwitchErosion, [
    \amp, 0.65,
    \density, 0.5,
    \subLevel, 0.7,
    \subFreq, 28,
    \reverbMix, 0.45,
    \roomSize, 0.95,
    \damp, 0.7,
    \distAmt, 0.55,
    \tempo, 90,
    \div, 3,
    \swing, 0.0,
    \fbAmt, 0.65,
    \delayDiv, 2,
    \noiseAmt, 0.9,
    \bufnum, ~scopeBufE.bufnum
]);
)

// --- Parameter Presets ---

~subFilterSwitchErosion.set(\tempo, 60, \div, 2, \fbAmt, 0.72, \reverbMix, 0.55);
~subFilterSwitchErosion.set(\tempo, 120, \div, 6, \fbAmt, 0.45, \density, 0.8);
~subFilterSwitchErosion.set(\delayDiv, 4, \distAmt, 0.7);
~subFilterSwitchErosion.set(\subFreq, 24, \subLevel, 0.85);
~subFilterSwitchErosion.set(\noiseAmt, 1.0, \density, 0.9);
~subFilterSwitchErosion.set(\reverbMix, 0.6, \roomSize, 0.98, \damp, 0.8);