// ============================================================
// v5 — logisticMap_spectralMorph
// Spectral morphing / holographic dominance / bright tone
// ============================================================

(
~scopeBuf = Buffer.alloc(s, 2048, 2);

~logisticMapSonification = Synth(\logisticMap_chaoticSonification, [
    \amp, 0.9,
    \r, 3.6,                      // inicio de caos
    \x0, 0.6,
    \mapRate, 12,
    \baseFreq, 90,
    \freqRange, 500,
    \subFreq, 40,
    \subLevel, 0.6,
    \bodySubLevel, 0.45,
    \infrasubLevel, 0.2,
    \tuningLFORate, 0.1,
    \tuningLFOAmt, 0.04,
    \detuneAmt, 0.18,
    \sourceNoise, 0.5,
    \rq, 0.1,
    \sourceLPF, 3000,
    \fbAmt, 0.7,
    \drive, 5.5,
    \distAmt, 0.85,
    \chaosThresh, 3.55,
    \explAttack, 0.002,
    \explDecay, 0.9,
    \explRate, 0.6,
    \explGain, 2.5,
    \presenceLevel, 0.15,
    \presenceRate, 0.15,
    \toneLPF, 5000,
    \toneLFORate, 0.1,
    \toneLFOAmt, 300,
    \subLFORate, 0.06,
    \subLFOAmt, 0.07,
    \combFreq, 60,
    \combDecay, 2.5,
    \combMix, 0.3,
    \guitarRevMix, 0.35,
    \guitarRevSize, 0.9,
    \guitarRevDamp, 0.6,
    \guitarLPF, 4000,
    \ghostFreq, 220,
    \ghostDetune, 0.012,
    \ghostLevel, 0.2,
    \ghostFormant, 400,
    \ghostEnvRate, 0.4,
    \ghostLPF, 2500,
    \ghostVibratoRate, 4.0,
    \ghostVibratoDepth, 0.01,
    \fftSize, 1024,
    \holoFreeze, 0.92,
    \holoScramble, 0.08,
    \holoMix, 0.55,               // holograma protagonista
    \holoLPF, 4500,
    \machinePulseLevel, 0.05,
    \machinePulseFreq, 2200,
    \breathRate, 0.03,
    \breathDepth, 0.5,
    \panSpread, 0.7,
    \rotateRate, 0.08,
    \reverbMix, 0.5,
    \hallSize, 0.94,
    \hallDamp, 0.75,
    \dryLevel, 1.0,
    \wetLevel, 0.7,
    \intimateMix, 0.25,
    \intimateSize, 0.4,
    \intimateDamp, 0.45,
    \glueAmt, 0.75,
    \breathAmpDepth, 0.25,
    \gain, 1.0,
    \bufnum, ~scopeBuf.bufnum
]);
)

// Presets v5
~logisticMapSonification.set(\holoFreeze, 0.5, \holoScramble, 0.3, \holoMix, 0.7);
~logisticMapSonification.set(\holoFreeze, 0.98, \holoScramble, 0.02, \holoMix, 0.6);
~logisticMapSonification.set(\holoLPF, 2500);
~logisticMapSonification.set(\holoLPF, 6000);
~logisticMapSonification.set(\r, 3.5699);   // borde exacto del caos
~logisticMapSonification.set(\r, 3.8284);   // ventana periódica
~logisticMapSonification.set(\mapRate, 30);
~logisticMapSonification.set(\mapRate, 6);