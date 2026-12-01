// ============================================================
// v4 — logisticMap_eventCloud
// Event-driven / sparse drone / dense discrete events
// ============================================================

(
~scopeBuf = Buffer.alloc(s, 2048, 2);

~logisticMapSonification = Synth(\logisticMap_chaoticSonification, [
    \amp, 0.9,
    \r, 3.7,                      // borde del caos
    \x0, 0.5,
    \mapRate, 4,                  // iteración muy lenta
    \baseFreq, 120,
    \freqRange, 600,
    \subFreq, 42,
    \subLevel, 0.5,
    \bodySubLevel, 0.35,
    \infrasubLevel, 0.15,
    \tuningLFORate, 0.2,
    \tuningLFOAmt, 0.02,
    \detuneAmt, 0.12,
    \sourceNoise, 0.7,
    \rq, 0.15,
    \sourceLPF, 2500,
    \fbAmt, 0.55,
    \drive, 5.0,
    \distAmt, 0.8,
    \chaosThresh, 3.5,
    \explAttack, 0.0005,
    \explDecay, 0.15,
    \explRate, 3.0,
    \explGain, 4.0,
    \presenceLevel, 0.25,
    \presenceRate, 0.6,
    \toneLPF, 4500,
    \toneLFORate, 0.3,
    \toneLFOAmt, 250,
    \subLFORate, 0.15,
    \subLFOAmt, 0.06,
    \combFreq, 120,
    \combDecay, 0.8,
    \combMix, 0.15,
    \guitarRevMix, 0.3,
    \guitarRevSize, 0.85,
    \guitarRevDamp, 0.55,
    \guitarLPF, 5000,
    \ghostFreq, 330,
    \ghostDetune, 0.01,
    \ghostLevel, 0.3,
    \ghostFormant, 600,
    \ghostEnvRate, 1.2,
    \ghostLPF, 3500,
    \ghostVibratoRate, 5.0,
    \ghostVibratoDepth, 0.01,
    \fftSize, 512,
    \holoFreeze, 0.3,
    \holoScramble, 0.25,
    \holoMix, 0.25,
    \holoLPF, 5000,
    \machinePulseLevel, 0.15,
    \machinePulseFreq, 3000,
    \breathRate, 0.08,
    \breathDepth, 0.4,
    \panSpread, 0.85,
    \rotateRate, 0.15,
    \reverbMix, 0.4,
    \hallSize, 0.9,
    \hallDamp, 0.65,
    \dryLevel, 1.1,
    \wetLevel, 0.6,
    \intimateMix, 0.15,
    \intimateSize, 0.3,
    \intimateDamp, 0.35,
    \glueAmt, 0.6,
    \breathAmpDepth, 0.15,
    \gain, 1.1,
    \bufnum, ~scopeBuf.bufnum
]);
)

// Presets v4
~logisticMapSonification.set(\mapRate, 2);
~logisticMapSonification.set(\mapRate, 12);
~logisticMapSonification.set(\explRate, 0.5, \explDecay, 0.4);
~logisticMapSonification.set(\explRate, 8.0, \explDecay, 0.08);
~logisticMapSonification.set(\ghostEnvRate, 0.4);
~logisticMapSonification.set(\ghostEnvRate, 4.0);
~logisticMapSonification.set(\r, 3.5);
~logisticMapSonification.set(\r, 3.95);