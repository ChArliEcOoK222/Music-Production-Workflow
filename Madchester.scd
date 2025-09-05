(
// Boot server
s.waitForBoot {

    // ~tempo in beats per minute
    ~tempo = 110/60; // Baggy grooves are around 100–120 BPM

    // Master clock
    TempoClock.default.tempo = ~tempo;

    //////////////////////////////////////////
    // DRUMS
    //////////////////////////////////////////
    // Simple kick-snare-hat pattern
    SynthDef(\drums, { |out=0, buf=0, rate=1, amp=0.5|
        var sig = PlayBuf.ar(1, buf, rate * BufRateScale.kr(buf), loop: 0);
        sig = sig * amp;
        Out.ar(out, sig!2);
    }).add;

    // Load your own drum samples
    ~kick = Buffer.read(s, Platform.resourceDir +/+ "sounds/a11wlk01.wav"); // replace with your kick sample
    ~snare = Buffer.read(s, Platform.resourceDir +/+ "sounds/a11wlk01.wav"); // replace with snare sample
    ~hat = Buffer.read(s, Platform.resourceDir +/+ "sounds/a11wlk01.wav"); // replace with hat sample

    //////////////////////////////////////////
    // BASS
    //////////////////////////////////////////
    SynthDef(\bass, { |freq=55, amp=0.2, sustain=0.4|
        var env = EnvGen.kr(Env.perc(0.01, sustain), doneAction: 2);
        var sig = SinOsc.ar(freq) * env * amp;
        sig = LPF.ar(sig, 800);
        Out.ar(0, sig!2);
    }).add;

    //////////////////////////////////////////
    // GUITAR-LIKE TEXTURE (chorused synth)
    //////////////////////////////////////////
    SynthDef(\guitarish, { |freq=220, amp=0.1, sustain=0.5|
        var env = EnvGen.kr(Env.perc(0.01, sustain), doneAction: 2);
        var sig = Saw.ar(freq) * env * amp;
        sig = CombN.ar(sig, 0.3, [0.2, 0.21], 3); // chorus/echo
        Out.ar(0, sig);
    }).add;

    //////////////////////////////////////////
    // PATTERNS (song structure)
    //////////////////////////////////////////
    // Drums
    Pdef(\drumseq,
        Pbind(
            \instrument, \drums,
            \dur, Pseq([1, 1, 1, 1], inf), // quarter beats
            \buf, Pseq([~kick, ~snare, ~kick, ~snare], inf),
            \amp, 0.8
        )
    );

    // Hi-hats
    Pdef(\hatseq,
        Pbind(
            \instrument, \drums,
            \dur, 0.5, // 8th notes
            \buf, ~hat,
            \amp, 0.2
        )
    );

    // Bassline (groovy repeating riff)
    Pdef(\bassline,
        Pbind(
            \instrument, \bass,
            \dur, Pseq([0.5, 0.5, 1, 0.5, 0.5, 1], inf),
            \freq, Pseq([55, 55, 73, 55, 82, 55].midicps, inf),
            \amp, 0.3
        )
    );

    // Guitar riff
    Pdef(\guitar,
        Pbind(
            \instrument, \guitarish,
            \dur, 2,
            \freq, Pseq([220, 330, 440, 330], inf),
            \amp, 0.15
        )
    );

    //////////////////////////////////////////
    // STRUCTURE (sections)
    //////////////////////////////////////////
    // Intro: just drums
    Routine({
        Pdef(\drumseq).play;
        16.wait;

        // Verse: add bass
        Pdef(\bassline).play;
        32.wait;

        // Chorus: add guitar
        Pdef(\guitar).play;
        16.wait;

        // Break: drop guitar, keep bass + drums
        Pdef(\guitar).stop;
        16.wait;

        // Outro: jam with everything
        Pdef(\guitar).play;
        32.wait;

        // Fade out
        Pdef(\drumseq).stop;
        Pdef(\hatseq).stop;
        Pdef(\bassline).stop;
        Pdef(\guitar).stop;
    }).play;
};
)