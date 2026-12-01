// ============================================================
// subGlitchResonant
// Resonant Excitation / Spectral Ringing Glitch System
//
// Architecture:
// - Threshold-based A/B regime switching (slow LFO crossing).
// - TDuty + Dust event generation per regime.
// - Pink and white noise sources.
// - Sub oscillator (fundamental + partials), gated in regime A.
// - Resonant filter bank (Ringz) excited by click layer.
// - Band-limited noise bursts.
// - Noise pad through BPF.
// - Split saturation (clean + saturated recombined).
// - Stereo processing, reverberation and output limiting.
// ============================================================

(
SynthDef(\subGlitchResonant, {
    |out = 0, amp = 0.45, density = 0.75, clickAmt = 0.8,
     subLevel = 0.55, subFreq = 38, reverbMix = 0.45,
     roomSize = 0.9, damp = 0.35, distAmt = 0.35,
     resoDecay = 0.6, resoSpread = 1.5|

    var parameter, delta, previous, crossing;
    var regimeA, regimeB, transition;
    var glitchTrig, triggerStream, rateA, rateB;
    var sub, subMod, subEnv, subDuck, sub2;
    var resoFreqs, resoBank, clickExcite;
    var clicks, clickEnv, clickNoise, clickDelay;
    var noiseBurst, noiseEnv, padNoise, padEnv;
    var dryL, dryR, wet, signal, glitchBus, glitchClean;

    // --- Threshold and crossing ---
    parameter = SinOsc.kr(0.25).range(0.15, 0.85);
    delta = parameter - 0.5;
    previous = Delay1.kr(delta);
    crossing = ((delta >= 0) * (previous < 0))
             + ((delta < 0) * (previous >= 0));

    regimeA = (delta < 0);
    regimeB = (delta >= 0);
    transition = Trig1.kr(crossing, 0.05);

    // --- Trigger density per regime ---
    rateA = 3 + (density * 10);
    rateB = 40 + (density * 60);
    triggerStream = TDuty.ar(
        Drand([0.025, 0.05, 0.1, 0.2] * (1 - (density * 0.5)), inf),
        0,
        Drand([0.85, 0.95, 1.0], inf)
    ) * regimeB;
    glitchTrig = triggerStream
        + Dust.kr(rateA * regimeA)
        + Dust.kr(rateB * regimeB)
        + Trig1.kr(crossing, 0.008)
        + (transition * 80);

    // --- Sub oscillator ---
    subMod = LFNoise1.kr(0.12).range(0.75, 1.0);
    sub = SinOsc.ar(subFreq, 0, 1.0);
    sub = sub + (SinOsc.ar(subFreq * 1.5, 0, 0.35));
    sub = sub + (SinOsc.ar(subFreq * 0.5, 0, 0.2));
    sub = LPF.ar(sub, 100 + (LFNoise1.kr(0.08).range(0, 50)));

    sub2 = SinOsc.ar(subFreq * 0.75, 0, 0.4);
    sub2 = LPF.ar(sub2, 60) * (1 + (LFNoise0.kr(0.5).range(-0.2, 0.2)));

    subEnv = LFNoise2.kr(0.08).range(0.65, 1.0);
    sub = (sub + sub2) * subEnv * subMod * subLevel * regimeA;

    subDuck = 1 - (Decay2.ar(K2A.ar(glitchTrig), 0.01, 0.18) * 0.35);
    sub = sub * subDuck;

    // --- Click excitation (feeds the resonator bank) ---
    clickEnv = Decay.ar(glitchTrig, 0.0004);
    clickNoise = PinkNoise.ar(clickEnv * 2.8);
    clickExcite = BPF.ar(clickNoise, 12000, 0.7, 22);
    clickExcite = (clickExcite * 1.5).tanh;

    // --- Resonant filter bank (excited by clicks) ---
    resoFreqs = [110, 220, 440, 880, 1760].collect { |f, i|
        f * resoSpread * LFNoise0.kr(3).range(0.98, 1.02)
    };
    resoBank = Mix(
        resoFreqs.collect { |freq, i|
            Ringz.ar(
                clickExcite,
                freq,
                resoDecay * (1.0 / (i + 1))
            ) * (0.14 / (i + 1))
        }
    );

    // --- Click layer (post-resonator, for transient clarity) ---
    clickDelay = CombC.ar(clickExcite, 0.08, 0.045, 0.6);
    clicks = (clickExcite * clickAmt) + (clickDelay * 0.4);

    // --- Noise burst layer ---
    noiseEnv = Decay2.ar(glitchTrig, 0.001, 0.06);
    noiseBurst = WhiteNoise.ar(1);
    noiseBurst = LPF.ar(noiseBurst, 8000);
    noiseBurst = HPF.ar(noiseBurst, 200);
    noiseBurst = noiseBurst * noiseEnv * 0.15;

    // --- Noise pad ---
    padEnv = LFNoise2.kr(0.05).range(0.3, 1.0);
    padNoise = PinkNoise.ar(padEnv * 0.08);
    padNoise = BPF.ar(padNoise, 400 + (LFNoise1.kr(0.1).range(0, 600)), 0.8);
    padNoise = LPF.ar(padNoise, 4000);

    // --- Sum and split saturation ---
    glitchBus = resoBank + clicks + noiseBurst + padNoise;
    glitchClean = glitchBus * (1 - (regimeB * distAmt * 0.5));
    glitchBus = (glitchBus * (regimeB * distAmt * 2)).tanh;
    glitchBus = glitchClean + glitchBus;

    // --- Stereo ---
    dryL = sub + glitchBus;
    dryR = sub + DelayC.ar(glitchBus, 0.006, 0.003);

    // --- Reverb ---
    wet = FreeVerb2.ar(
        dryL, dryR, 1.0,
        roomSize + (regimeB * 0.06),
        damp - (regimeB * 0.1)
    );
    wet = LPF.ar(wet, 6500);

    signal = [
        (dryL * (1 - reverbMix)) + (wet[0] * reverbMix * 0.7),
        (dryR * (1 - reverbMix)) + (wet[1] * reverbMix * 0.7)
    ];

    // --- Output ---
    signal = LeakDC.ar(signal);
    signal = Limiter.ar(signal, 0.95, 0.01);

    Out.ar(out, signal * amp);
}).add;
)

s.sync;

// Instance parameters
(
~subGlitch = Synth(\subGlitchResonant, [
    \amp, 0.45,
    \density, 0.9,
    \clickAmt, 0.6,
    \subLevel, 0.8,
    \subFreq, 38,
    \reverbMix, 0.35,
    \roomSize, 0.88,
    \damp, 0.35,
    \distAmt, 0.45,
    \resoDecay, 0.6,
    \resoSpread, 1.5
]);
)

// --- Parameter Presets ---

// 01. Short resonant tails
~subGlitch.set(\resoDecay, 0.25, \resoSpread, 1.0);
// 02. Long singing resonances
~subGlitch.set(\resoDecay, 1.4, \resoSpread, 2.0);
// 03. Dense high-regime activity
~subGlitch.set(\density, 1.0, \distAmt, 0.6);
// 04. Dark sub-heavy variant
~subGlitch.set(\subFreq, 30, \subLevel, 0.9);
// 05. Wider stereo space
~subGlitch.set(\reverbMix, 0.5, \roomSize, 0.96, \damp, 0.55);