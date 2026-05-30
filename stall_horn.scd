// Boeing 737 Stall Warning Horn
// Alternating: HIGH (1600 Hz) and LOW (900 Hz), starting on HIGH
// 8 of each = 16 notes total
// dur = 0.080s, overlap = 0.020s (legato = 1.25)
//
// Overtones per note:
//   HIGH 1600 Hz: + 3150 Hz (slightly inharmonic 2nd partial)
//   LOW  900 Hz:  + 1800 Hz (2nd harmonic), + 2700 Hz (3rd harmonic)

s.boot;
(
SynthDef(\stallHorn, {
    arg fund = 1600,
        amp = 0.5,
        gate = 1,
        atk = 0.008,
        rel = 0.025;

    var env, sig;

    env = EnvGen.kr(
        Env.asr(atk, 1.0, rel, curve: \lin),
        gate: gate,
        doneAction: 2
    );

    // Pulse wave for buzzer harshness instead of sine
    sig = Pulse.ar(fund, 0.5);

    // Clip hard to add aggressive harmonics
    sig = (sig * 3.0).clip2(1.0);

    // Small detuned copy for thickness/beating
    sig = sig + (Pulse.ar(fund * 1.007, 0.5) * 0.4);

    // Highpass to cut muddiness, keep the bite
    sig = HPF.ar(sig, 200);

    sig = sig * amp * env;
    Out.ar(0, [sig, sig]);
}).add;
)

(
Pbind(
    \instrument, \stallHorn,
    \fund, Pseq(Array.fill(8, [1600, 900]).flat ++ [\rest], inf),
    \dur,  Pseq(Array.fill(16, 0.080) ++ [2.0], inf),
    \amp,    0.6,
    \legato, 1.25,
    \atk,    0.008,
    \rel,    0.025,
).play;
)

