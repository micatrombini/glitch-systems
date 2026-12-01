// ============================================================
// v3 — logisticMap_chaosStorm
// Full chaos / aggressive saturation / dense event activity
// ============================================================

(
~scopeBuf = Buffer.alloc(s, 2048, 2);

~logisticMapSonification = Synth(\logisticMap_chaoticSonification, [
    \amp, 1.0,
    \r, 3.99,                     // caos pleno (Ulam)
    \x0, 0.7,
    \mapRate, 60,                 // iteración rápida
    \baseFreq, 80,
    \freqRange, 800,
    \subFreq, 45,
    \subLevel, 0.7,
    \bodySubLevel, 0.5,
    \infrasubLevel, 0.2,
    \tuningLFORate, 0.15,
    \tuningLFOAmt, 0.06,
    \detuneAmt, 0.3,
    \sourceNoise, 0.3,
    \rq, 0.12,
    \sourceLPF, 3500,
    \fbAmt, 0.85,
    \drive, 9.0,
    \distAmt, 1.0,
    \chaosThresh, 3.5,
    \explAttack, 0.001,
    \explDecay, 0.6,
    \explRate, 1.2,
    \explGain, 3.0,
    \presenceLevel, 0.2,
    \presenceRate, 0.3,
    \toneLPF, 6000,
    \toneLFORate, 0.2,
    \toneLFOAmt, 400,
    \subLFORate, 0.1,
    \subLFOAmt, 0.1,
    \combFreq, 80,
    \combDecay, 1.5,
    \combMix, 0.25,
    \guitarRevMix, 0.25,
    \guitarRevSize, 0.7,
    \guitarRevDamp, 0.5,
    \guitarLPF, 6000,
    \ghostFreq, 440,
    \ghostDetune, 0.015,
    \ghostLevel, 0.25,
    \ghostFormant, 800,
    \ghostEnvRate, 0.8,
    \ghostLPF, 4000,
    \ghostVibratoRate, 8.0,
    \ghostVibratoDepth, 0.005,
    \fftSize, 512,
    \holoFreeze, 0.4,
    \holoScramble, 0.35,
    \holoMix, 0.35,
    \holoLPF, 6000,
    \machinePulseLevel, 0.12,
    \machinePulseFreq, 3500,
    \breathRate, 0.06,
    \breathDepth, 0.3,
    \panSpread, 0.6,
    \rotateRate, 0.2,
    \reverbMix, 0.35,
    \hallSize, 0.88,
    \hallDamp, 0.6,
    \dryLevel, 1.2,
    \wetLevel, 0.5,
    \intimateMix, 0.1,
    \intimateSize, 0.25,
    \intimateDamp, 0.3,
    \glueAmt, 0.5,
    \breathAmpDepth, 0.1,
    \gain, 1.2,
    \bufnum, ~scopeBuf.bufnum
]);
)

// Presets v3
~logisticMapSonification.set(\r, 3.7);
~logisticMapSonification.set(\r, 3.83);
~logisticMapSonification.set(\r, 3.9);
~logisticMapSonification.set(\mapRate, 120);
~logisticMapSonification.set(\drive, 12, \distAmt, 1.0);
~logisticMapSonification.set(\explRate, 3.0, \explGain, 4.0);