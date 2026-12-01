(
SynthDef(\stateJumpSystem_v3, {
    |out = 0, amp = 0.5, density = 0.6,
     subLevel = 0.55, subFreq = 40, reverbMix = 0.32,
     roomSize = 0.86, damp = 0.45, distAmt = 0.35,
     tempo = 120, div = 4, swing = 0.0,
     fbAmt = 0.5, delayDiv = 3, noiseAmt = 0.8, bufnum = 0,
     sticky = 0.6|

    var clock, pulse, stateIdx, stateTrig;
    var transSel, nextIdx;
    var stateFreq, stateQ, stateSubRatio, stateFb, stateGain;
    var noiseSrc, bpf, switched;
    var sub, subGlide, subDuck;
    var delayLine, fb, delaySig, delayMix;
    var glitchL, glitchR;
    var cleanL, cleanR, clippedL, clippedR;
    var dryL, dryR, wet, signal;
    var saturation, reverbAmount, beatDur, delayDur;

    beatDur = 60 / tempo.clip(20, 300);

    // --- 01. CLOCK + PULSE ---
    clock = Impulse.kr((tempo.clip(20, 300) / 60) * div.clip(1, 16));
    pulse = PulseDivider.kr(clock, 2, 0);

    // --- 02. MARKOV MATRIX STATE INDEX (v3) ---
    // Cada estado elige su próximo estado con probabilidades distintas.
    // sticky = probabilidad de quedarse en el mismo estado.
    // Matriz (filas = estado actual, columnas = destino):
    //   0 -> [s, (1-s)/3, (1-s)/3, (1-s)/3]
    //   1 -> [(1-s)/3, s, (1-s)/3, (1-s)/3]
    //   2 -> [(1-s)/3, (1-s)/3, s, (1-s)/3]
    //   3 -> [(1-s)/3, (1-s)/3, (1-s)/3, s]
    // Implementada con Dswitch + Drand ponderado por estado actual.
    stateIdx = Demand.kr(pulse, 0,
        Dswitch([
            Drand([0, 0, 0, 1, 2, 3], inf),  // desde 0 (más probable 0)
            Drand([1, 0, 1, 2, 3, 1], inf),  // desde 1 (más probable 1)
            Drand([2, 0, 1, 2, 3, 2], inf),  // desde 2 (más probable 2)
            Drand([3, 0, 1, 2, 3, 3], inf)   // desde 3 (más probable 3)
        ], Dseq([0, 1, 2, 3], inf))
    );

    // Mezcla con sticky para controlar "cuánto se queda" en un estado
    transSel = Demand.kr(pulse, 0, Dwhite(0, 1, inf));
    stateIdx = Select.kr(transSel < sticky, [stateIdx, stateIdx]);

    stateTrig = Trig1.kr(pulse, 0.03);

    // --- 03. STATE MATRIX ---
    stateFreq     = Select.kr(stateIdx, [420, 900, 1800, 3200]);
    stateQ        = Select.kr(stateIdx, [0.18, 0.28, 0.42, 0.55]);
    stateSubRatio = Select.kr(stateIdx, [1.0, 1.5, 2.0, 1.25]);
    stateFb       = Select.kr(stateIdx, [0.35, 0.55, 0.7, 0.45]);
    stateGain     = Select.kr(stateIdx, [1.6, 1.2, 1.0, 1.4]);

    // --- 04. NOISE SOURCE ---
    noiseSrc = PinkNoise.ar(0.8) + WhiteNoise.ar(0.2);

    // --- 05. BPF driven by state ---
    bpf = BPF.ar(noiseSrc, stateFreq, stateQ);
    switched = bpf * stateGain;
    switched = switched * LFNoise2.kr(0.12 + (density.clip(0,1) * 0.2)).range(0.5, 1.0);
    switched = switched * noiseAmt.clip(0, 1.5);

    // --- 06. SUB-BASS ---
    subGlide = Lag.kr(subFreq.clip(20, 80) * stateSubRatio, 0.06);
    sub = SinOsc.ar(subGlide);
    sub = LPF.ar(sub, 80 + (stateIdx * 15));
    sub = sub * LFNoise2.kr(0.05).range(0.6, 1.0) * subLevel.clip(0, 1);
    sub = sub * (0.6 + (stateIdx * 0.1));

    // --- 07. DUCKING ---
    subDuck = 1 - (Decay2.kr(stateTrig, 0.008, 0.22) * 0.45);
    sub = sub * subDuck;

    // --- 08. STEREO FEEDBACK DELAY ---
    delayDur = beatDur * (1 / delayDiv.clip(1, 8));
    delayLine = DelayC.ar(switched, 0.6,
        Lag.kr(delayDur * (1 + (stateIdx * 0.15)), 0.12));

    fb = Lag.kr(stateFb * fbAmt.clip(0, 0.75), 0.2).clip(0, 0.8);

    delaySig = LocalIn.ar(2);
    delaySig = [
        delayLine + (delaySig[0] * fb),
        DelayC.ar(delayLine, 0.05, delayDur * 0.25) + (delaySig[1] * fb)
    ];
    delaySig = delaySig.tanh;
    LocalOut.ar(delaySig);

    delayMix = delaySig * (0.35 + (stateIdx * 0.06));

    // --- 09. STEREO SUM ---
    glitchL = switched + delayMix[0];
    glitchR = switched + delayMix[1];

    // --- 10. PARALLEL SATURATION ---
    saturation = distAmt.clip(0, 1);
    cleanL = glitchL * (1 - (stateIdx * saturation * 0.08));
    cleanR = glitchR * (1 - (stateIdx * saturation * 0.08));
    clippedL = (glitchL * (1 + (stateIdx * saturation * 0.7))).clip(-0.9, 0.9);
    clippedR = (glitchR * (1 + (stateIdx * saturation * 0.7))).clip(-0.9, 0.9);

    dryL = sub + cleanL + (clippedL * 0.7);
    dryR = sub + cleanR + (clippedR * 0.7);

    // --- 11. REVERB ---
    wet = FreeVerb2.ar(dryL, dryR, 1.0, roomSize.clip(0,1), damp.clip(0,1));
    wet = LPF.ar(wet, 6500);
    reverbAmount = reverbMix.clip(0, 0.6);
    signal = [
        (dryL * (1 - reverbAmount)) + (wet[0] * reverbAmount * 0.75),
        (dryR * (1 - reverbAmount)) + (wet[1] * reverbAmount * 0.75)
    ];

    // --- 12. OUTPUT ---
    signal = LeakDC.ar(signal);
    signal = Limiter.ar(signal, 0.95, 0.01);
    Out.ar(out, signal * amp.clip(0, 1));
    ScopeOut2.ar(signal, bufnum);
}).add;
)

s.sync;
~scopeBufR = Buffer.alloc(s, 2048, 2);
s.sync;

(
~stateJumpSystem_v3 = Synth(\stateJumpSystem_v3, [
    \amp, 0.7, \density, 0.6, \subLevel, 0.55, \subFreq, 40,
    \reverbMix, 0.32, \roomSize, 0.86, \damp, 0.45, \distAmt, 0.35,
    \tempo, 120, \div, 4, \swing, 0.0, \fbAmt, 0.5, \delayDiv, 3,
    \noiseAmt, 0.8, \sticky, 0.6, \bufnum, ~scopeBufR.bufnum
]);
)

// Presets
~stateJumpSystem_v3.set(\sticky, 0.9);
~stateJumpSystem_v3.set(\sticky, 0.2);
~stateJumpSystem_v3.set(\tempo, 140, \div, 8, \delayDiv, 4);
~stateJumpSystem_v3.set(\distAmt, 0.65, \noiseAmt, 1.0);
~stateJumpSystem_v3.set(\subFreq, 32, \subLevel, 0.7);
~stateJumpSystem_v3.set(\reverbMix, 0.5, \roomSize, 0.95, \damp, 0.65);