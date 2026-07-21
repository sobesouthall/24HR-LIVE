import React from 'react';
import {
  AbsoluteFill,
  Composition,
  Easing,
  Img,
  Sequence,
  interpolate,
  registerRoot,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from 'remotion';
import {Audio, Video} from '@remotion/media';

const WIDTH = 1920;
const HEIGHT = 1080;
const FPS = 30;
const DURATION_SECONDS = 132;

const COLORS = {
  ink: '#061117',
  inkSoft: '#0b1b24',
  teal: '#21e7df',
  aqua: '#81ead9',
  warm: '#ffb36c',
  white: '#f4f8f6',
  muted: '#9db8ba',
};

const frameFor = (seconds: number) => Math.round(seconds * FPS);
const media = (name: string) => staticFile(`media/${name}`);
const still = (name: string) => staticFile(`stills/${name}`);

type VideoShot = {
  type: 'video';
  at: number;
  duration: number;
  src: string;
  trim: number;
  objectPosition?: string;
};

type ImageShot = {
  type: 'image';
  at: number;
  duration: number;
  src: string;
  fit?: 'cover' | 'contain';
  objectPosition?: string;
  zoom?: number;
};

type Shot = VideoShot | ImageShot;

const shots: Shot[] = [
  {type: 'video', at: 0, duration: 1.9, src: 'ai-cinematic.mp4', trim: 0},
  {type: 'video', at: 1.9, duration: 2.1, src: 'trailer.mp4', trim: 42.8},
  {type: 'video', at: 4, duration: 2.29, src: 'ai-cinematic.mp4', trim: 4},
  {type: 'video', at: 6.29, duration: 1.96, src: 'ai-cinematic.mp4', trim: 6.29},
  {type: 'video', at: 8.25, duration: 1.65, src: 'stage-room-reveal.mp4', trim: 4.8},

  {type: 'video', at: 9.9, duration: 1.8, src: 'gameplay.mp4', trim: 0},
  {type: 'video', at: 11.7, duration: 3.3, src: 'stage-room-reveal.mp4', trim: 0.3},
  {type: 'video', at: 15, duration: 3.3, src: 'trailer.mp4', trim: 30.1},
  {type: 'video', at: 18.3, duration: 2.9, src: 'gameplay.mp4', trim: 13.8},
  {type: 'video', at: 21.2, duration: 2.61, src: 'stage-interaction.mp4', trim: 0.3},

  {type: 'video', at: 23.81, duration: 3.2, src: 'stage-stream-start.mp4', trim: 0.8},
  {type: 'video', at: 27.01, duration: 3.1, src: 'stage-ui-test.mp4', trim: 0.5},
  {type: 'video', at: 30.11, duration: 3.3, src: 'gameplay.mp4', trim: 29.4},
  {type: 'video', at: 33.41, duration: 3.25, src: 'gameplay.mp4', trim: 35.7},
  {type: 'video', at: 36.66, duration: 2.95, src: 'stage-chaos.mp4', trim: 1.5},

  {type: 'video', at: 47.01, duration: 3.95, src: 'stage-room-reveal.mp4', trim: 0.4},
  {type: 'video', at: 50.96, duration: 3.3, src: 'stage-mod-alert.mp4', trim: 1.7},
  {type: 'video', at: 54.26, duration: 3.3, src: 'gameplay.mp4', trim: 29.5},
  {type: 'video', at: 57.56, duration: 3.3, src: 'gameplay.mp4', trim: 35.8},
  {type: 'video', at: 60.86, duration: 4.47, src: 'stage-chaos.mp4', trim: 1},

  {type: 'video', at: 65.33, duration: 3.02, src: 'stage-ui-test.mp4', trim: 3},
  {type: 'image', at: 68.35, duration: 3.9, src: 'future-callback.png', zoom: 0.025},
  {type: 'image', at: 72.25, duration: 3.75, src: 'recap-validated.png', zoom: 0.02},
  {type: 'image', at: 76, duration: 4, src: 'recap-callback-sheet.png', fit: 'contain'},

  {type: 'video', at: 80, duration: 1.96, src: 'ai-cinematic.mp4', trim: 6.29},
  {type: 'video', at: 81.96, duration: 4.28, src: 'stage-chaos.mp4', trim: 1},
  {type: 'image', at: 86.24, duration: 4.11, src: 'variant-coastal.png', zoom: 0.035},
  {type: 'image', at: 90.35, duration: 3.29, src: 'variant-cherry.png', zoom: 0.03},
  {type: 'video', at: 93.64, duration: 3.7, src: 'trailer.mp4', trim: 30.1},
  {type: 'video', at: 97.34, duration: 1.1, src: 'ai-cinematic.mp4', trim: 8.23},
  {type: 'video', at: 98.44, duration: 4.11, src: 'gameplay.mp4', trim: 49.8},
  {type: 'video', at: 102.55, duration: 3.02, src: 'trailer.mp4', trim: 36.4},
  {type: 'video', at: 105.57, duration: 3.34, src: 'stage-interaction.mp4', trim: 0.8},
  {type: 'video', at: 108.91, duration: 4.26, src: 'ai-cinematic.mp4', trim: 4},

  {type: 'video', at: 113.17, duration: 3.23, src: 'stage-room-reveal.mp4', trim: 4.5},
  {type: 'video', at: 116.4, duration: 3, src: 'gameplay.mp4', trim: 53.2},
  {type: 'video', at: 119.4, duration: 2.5, src: 'trailer.mp4', trim: 42.8},
  {type: 'video', at: 121.9, duration: 3.1, src: 'trailer.mp4', trim: 44},
];

const FontFaces: React.FC = () => (
  <style>{`
    @font-face {
      font-family: Inter24;
      src: url("${staticFile('fonts/InterVariable.ttf')}") format("truetype");
      font-style: normal;
      font-weight: 100 900;
    }
    @font-face {
      font-family: Spiced24;
      src: url("${staticFile('fonts/SpicedRumSupernova.ttf')}") format("truetype");
      font-style: normal;
      font-weight: 400;
    }
    * { box-sizing: border-box; }
  `}</style>
);

const ShotVisual: React.FC<{shot: Shot}> = ({shot}) => {
  const frame = useCurrentFrame();
  const durationInFrames = frameFor(shot.duration);

  if (shot.type === 'video') {
    return (
      <Video
        src={media(shot.src)}
        trimBefore={frameFor(shot.trim)}
        trimAfter={frameFor(shot.trim + shot.duration)}
        muted
        style={{
          width: '100%',
          height: '100%',
          objectFit: 'cover',
          objectPosition: shot.objectPosition ?? 'center center',
        }}
      />
    );
  }

  return (
    <AbsoluteFill style={{backgroundColor: COLORS.ink, overflow: 'hidden'}}>
      <Img
        src={still(shot.src)}
        style={{
          width: '100%',
          height: '100%',
          objectFit: shot.fit ?? 'cover',
          objectPosition: shot.objectPosition ?? 'center center',
          scale: interpolate(
            frame,
            [0, durationInFrames],
            [1, 1 + (shot.zoom ?? 0)],
            {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'},
          ),
        }}
      />
    </AbsoluteFill>
  );
};

const FootageTimeline: React.FC = () => (
  <>
    {shots.map((shot, index) => (
      <Sequence
        key={`${shot.at}-${shot.type}-${index}`}
        from={frameFor(shot.at)}
        durationInFrames={frameFor(shot.duration)}
        premountFor={FPS}
      >
        <ShotVisual shot={shot} />
      </Sequence>
    ))}
  </>
);

const Vignette: React.FC = () => (
  <AbsoluteFill
    style={{
      pointerEvents: 'none',
      background:
        'radial-gradient(ellipse at center, transparent 48%, rgba(2,8,12,0.30) 100%), linear-gradient(180deg, rgba(2,8,12,0.12), transparent 24%, transparent 78%, rgba(2,8,12,0.16))',
    }}
  />
);

const FadeInBlock: React.FC<{
  children: React.ReactNode;
  justify?: 'flex-start' | 'center' | 'flex-end';
}> = ({children, justify = 'flex-start'}) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        display: 'flex',
        justifyContent: justify,
        opacity: interpolate(frame, [0, 14], [0, 1], {
          easing: Easing.bezier(0.16, 1, 0.3, 1),
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        }),
        translate: interpolate(frame, [0, 18], ['0px 22px', '0px 0px'], {
          easing: Easing.bezier(0.16, 1, 0.3, 1),
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        }),
      }}
    >
      {children}
    </div>
  );
};

const Eyebrow: React.FC<{children: React.ReactNode; tone?: 'teal' | 'warm'}> = ({
  children,
  tone = 'teal',
}) => (
  <div
    style={{
      color: tone === 'warm' ? COLORS.warm : COLORS.teal,
      fontFamily: 'Inter24, Segoe UI, sans-serif',
      fontWeight: 750,
      fontSize: 26,
      letterSpacing: 5,
      textTransform: 'uppercase',
    }}
  >
    {children}
  </div>
);

const GlassPanel: React.FC<{
  children: React.ReactNode;
  style?: React.CSSProperties;
}> = ({children, style}) => (
  <div
    style={{
      background: 'rgba(6,17,23,0.84)',
      border: '1px solid rgba(129,234,217,0.32)',
      boxShadow: '0 22px 70px rgba(0,0,0,0.34)',
      borderRadius: 22,
      ...style,
    }}
  >
    {children}
  </div>
);

const HookTitle: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        justifyContent: 'flex-end',
        padding: '0 104px 108px',
        fontFamily: 'Inter24, Segoe UI, sans-serif',
        background:
          'linear-gradient(90deg, rgba(3,10,15,0.86) 0%, rgba(3,10,15,0.38) 46%, transparent 72%)',
      }}
    >
      <div
        style={{
          width: 1010,
          opacity: interpolate(frame, [0, 12, 96, 116], [0, 1, 1, 0], {
            easing: Easing.bezier(0.16, 1, 0.3, 1),
            extrapolateLeft: 'clamp',
            extrapolateRight: 'clamp',
          }),
          translate: interpolate(frame, [0, 18], ['0px 28px', '0px 0px'], {
            easing: Easing.bezier(0.16, 1, 0.3, 1),
            extrapolateLeft: 'clamp',
            extrapolateRight: 'clamp',
          }),
        }}
      >
        <Eyebrow>A first-person streamer simulation</Eyebrow>
        <div
          style={{
            marginTop: 18,
            display: 'flex',
            alignItems: 'baseline',
            gap: 30,
            fontFamily: 'Spiced24, Inter24, sans-serif',
            fontSize: 154,
            lineHeight: 0.82,
            letterSpacing: 4,
            whiteSpace: 'nowrap',
          }}
        >
          <span style={{color: COLORS.white}}>24HR</span>
          <span
            style={{
              color: 'transparent',
              WebkitTextStroke: `4px ${COLORS.teal}`,
              textShadow: '0 0 32px rgba(33,231,223,0.22)',
            }}
          >
            LIVE
          </span>
        </div>
        <div
          style={{
            marginTop: 28,
            color: COLORS.white,
            fontSize: 36,
            fontWeight: 560,
            letterSpacing: 1.5,
          }}
        >
          One apartment. A simulated audience. Your choices become the show.
        </div>
      </div>
    </AbsoluteFill>
  );
};

const ChoiceOverlay: React.FC = () => (
  <AbsoluteFill
    style={{
      justifyContent: 'flex-end',
      padding: '0 104px 94px',
      background: 'linear-gradient(0deg, rgba(3,10,15,0.82), transparent 48%)',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock>
      <GlassPanel style={{padding: '28px 34px', display: 'flex', gap: 38, alignItems: 'center'}}>
        <div style={{minWidth: 260}}>
          <Eyebrow>One apartment</Eyebrow>
          <div style={{marginTop: 8, color: COLORS.white, fontSize: 34, fontWeight: 650}}>
            Two ways to play
          </div>
        </div>
        <div style={{width: 1, height: 82, background: 'rgba(129,234,217,0.28)'}} />
        <div>
          <div style={{color: COLORS.teal, fontSize: 48, fontWeight: 780}}>EXPLORE</div>
          <div style={{color: COLORS.muted, fontSize: 25}}>Clues · mini games · easter eggs</div>
        </div>
        <div style={{color: COLORS.warm, fontSize: 30, fontWeight: 700}}>OR</div>
        <div>
          <div style={{color: COLORS.warm, fontSize: 48, fontWeight: 780}}>ENTERTAIN</div>
          <div style={{color: COLORS.muted, fontSize: 25}}>Go live · balance the room</div>
        </div>
      </GlassPanel>
    </FadeInBlock>
  </AbsoluteFill>
);

const PersonaCallout: React.FC = () => (
  <AbsoluteFill
    style={{
      padding: '108px 104px',
      justifyContent: 'flex-end',
      alignItems: 'flex-start',
      background: 'linear-gradient(0deg, rgba(3,10,15,0.72), transparent 44%)',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock>
      <div>
        <Eyebrow>Session by session</Eyebrow>
        <div style={{marginTop: 8, color: COLORS.white, fontSize: 64, fontWeight: 720}}>
          A new audience persona.
        </div>
      </div>
    </FadeInBlock>
  </AbsoluteFill>
);

const SignalFlow: React.FC = () => (
  <AbsoluteFill
    style={{
      alignItems: 'center',
      paddingTop: 76,
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock justify="center">
      <GlassPanel
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: 24,
          padding: '16px 24px',
          borderRadius: 16,
        }}
      >
        {['PLAYER ACTION', 'GAME STATE', 'CHAT CONTEXT'].map((label, index) => (
          <React.Fragment key={label}>
            {index > 0 ? <span style={{color: COLORS.warm, fontSize: 28}}>→</span> : null}
            <span
              style={{
                color: index === 2 ? COLORS.teal : COLORS.white,
                fontSize: 23,
                fontWeight: 760,
                letterSpacing: 2.4,
              }}
            >
              {label}
            </span>
          </React.Fragment>
        ))}
      </GlassPanel>
    </FadeInBlock>
  </AbsoluteFill>
);

const PolishGridScene: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill style={{backgroundColor: COLORS.ink, overflow: 'hidden'}}>
      <Img
        src={still('polish-all-passes.png')}
        style={{
          width: '100%',
          height: '100%',
          objectFit: 'cover',
          scale: interpolate(frame, [0, 114], [1.02, 1.075], {
            extrapolateLeft: 'clamp',
            extrapolateRight: 'clamp',
          }),
        }}
      />
      <AbsoluteFill
        style={{
          background:
            'linear-gradient(90deg, rgba(3,10,15,0.94) 0%, rgba(3,10,15,0.58) 34%, transparent 68%)',
          justifyContent: 'flex-end',
          padding: '0 104px 96px',
          fontFamily: 'Inter24, Segoe UI, sans-serif',
        }}
      >
        <FadeInBlock>
          <div style={{maxWidth: 760}}>
            <Eyebrow tone="warm">Codex × Godot</Eyebrow>
            <div style={{marginTop: 10, color: COLORS.white, fontSize: 72, lineHeight: 1.02, fontWeight: 760}}>
              Ideas became a playable room.
            </div>
            <div style={{marginTop: 20, color: COLORS.muted, fontSize: 29, lineHeight: 1.35}}>
              Scene assembly · lighting · materials · UI iteration
            </div>
          </div>
        </FadeInBlock>
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

const BuildPipelineScene: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        background: 'linear-gradient(135deg, #07141b, #0d2029)',
        padding: '88px 100px',
        display: 'grid',
        gridTemplateColumns: '610px 1fr',
        gap: 42,
        fontFamily: 'Inter24, Segoe UI, sans-serif',
      }}
    >
      <FadeInBlock>
        <GlassPanel
          style={{
            width: '100%',
            height: '100%',
            padding: '36px 38px',
            display: 'flex',
            flexDirection: 'column',
          }}
        >
          <Eyebrow>Inside the pipeline</Eyebrow>
          <div
            style={{
              marginTop: 28,
              color: COLORS.aqua,
              fontFamily: 'Consolas, ui-monospace, monospace',
              fontSize: 25,
              lineHeight: 1.7,
            }}
          >
            <div style={{color: COLORS.muted}}>res://scripts/audience_canon/</div>
            <div>session_event_log.gd</div>
            <div>audience_canon_manager.gd</div>
            <div>audience_canon_recap_panel.gd</div>
          </div>
          <div style={{marginTop: 32, display: 'grid', gap: 13}}>
            {[
              ['01', 'VERIFIED GAMEPLAY EVENTS'],
              ['02', 'GPT-5.6 PERSONAS + RECAP'],
              ['03', 'VALIDATED CANON'],
              ['04', 'GODOT UI + CALLBACKS'],
            ].map(([number, label], index) => (
              <div
                key={number}
                style={{
                  display: 'grid',
                  gridTemplateColumns: '58px 1fr',
                  alignItems: 'center',
                  gap: 14,
                  opacity: interpolate(frame, [8 + index * 7, 20 + index * 7], [0, 1], {
                    extrapolateLeft: 'clamp',
                    extrapolateRight: 'clamp',
                  }),
                }}
              >
                <div style={{color: COLORS.warm, fontSize: 22, fontWeight: 760}}>{number}</div>
                <div style={{color: COLORS.white, fontSize: 23, fontWeight: 680, letterSpacing: 1.2}}>{label}</div>
              </div>
            ))}
          </div>
          <div style={{marginTop: 'auto', color: COLORS.muted, fontSize: 22, lineHeight: 1.45}}>
            Game rules stay authoritative. The model turns verified events into context, callbacks, and recap.
          </div>
        </GlassPanel>
      </FadeInBlock>
      <FadeInBlock>
        <div
          style={{
            width: '100%',
            height: '100%',
            overflow: 'hidden',
            borderRadius: 24,
            border: '1px solid rgba(33,231,223,0.38)',
            boxShadow: '0 22px 70px rgba(0,0,0,0.34)',
            background: '#08141b',
          }}
        >
          <Img
            src={still('baseline-vs-final.png')}
            style={{
              width: '100%',
              height: '145%',
              objectFit: 'cover',
              objectPosition: 'center top',
              translate: interpolate(frame, [0, 107], ['0px 0px', '0px -230px'], {
                easing: Easing.bezier(0.45, 0, 0.55, 1),
                extrapolateLeft: 'clamp',
                extrapolateRight: 'clamp',
              }),
            }}
          />
        </div>
      </FadeInBlock>
    </AbsoluteFill>
  );
};

const MetricsTag: React.FC = () => (
  <AbsoluteFill
    style={{
      justifyContent: 'flex-end',
      alignItems: 'center',
      paddingBottom: 74,
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock justify="center">
      <GlassPanel style={{padding: '17px 28px', display: 'flex', alignItems: 'center', gap: 21}}>
        <span style={{color: COLORS.warm, fontSize: 21, fontWeight: 800, letterSpacing: 2}}>CHOICES MOVE</span>
        {['DONATIONS', 'VIEWERS', 'CHAT', 'HYPE', 'QUALITY', 'STAMINA'].map((label) => (
          <span key={label} style={{color: COLORS.white, fontSize: 20, fontWeight: 670, letterSpacing: 1.2}}>
            {label}
          </span>
        ))}
      </GlassPanel>
    </FadeInBlock>
  </AbsoluteFill>
);

const MemoryCallout: React.FC = () => (
  <AbsoluteFill
    style={{
      justifyContent: 'flex-end',
      padding: '0 104px 94px',
      background: 'linear-gradient(0deg, rgba(3,10,15,0.78), transparent 45%)',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock>
      <div>
        <Eyebrow>Next stream</Eyebrow>
        <div style={{marginTop: 8, color: COLORS.white, fontSize: 67, fontWeight: 760}}>
          The chat comes back.
        </div>
        <div style={{marginTop: 10, color: COLORS.muted, fontSize: 29}}>
          Returning viewers · inside jokes · persistent lore
        </div>
      </div>
    </FadeInBlock>
  </AbsoluteFill>
);

const ParasocialCallout: React.FC = () => (
  <AbsoluteFill
    style={{
      justifyContent: 'center',
      alignItems: 'center',
      padding: '0 100px',
      background: 'linear-gradient(180deg, rgba(3,10,15,0.18), rgba(3,10,15,0.68))',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
      textAlign: 'center',
    }}
  >
    <FadeInBlock justify="center">
      <div>
        <Eyebrow>Single-player by design</Eyebrow>
        <div style={{marginTop: 12, color: COLORS.white, fontSize: 74, lineHeight: 1.04, fontWeight: 760}}>
          Multiplayer-like social pressure.
        </div>
      </div>
    </FadeInBlock>
  </AbsoluteFill>
);

const VariantLabel: React.FC<{name: string; detail: string; tone?: 'teal' | 'warm'}> = ({
  name,
  detail,
  tone = 'teal',
}) => (
  <AbsoluteFill
    style={{
      justifyContent: 'flex-end',
      padding: '0 104px 86px',
      background: 'linear-gradient(0deg, rgba(3,10,15,0.76), transparent 42%)',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock>
      <div>
        <Eyebrow tone={tone}>Room style</Eyebrow>
        <div style={{marginTop: 8, color: COLORS.white, fontSize: 62, fontWeight: 760}}>{name}</div>
        <div style={{marginTop: 8, color: COLORS.muted, fontSize: 27}}>{detail}</div>
      </div>
    </FadeInBlock>
  </AbsoluteFill>
);

const CozyModeTag: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        justifyContent: 'flex-end',
        alignItems: 'center',
        paddingBottom: 76,
        fontFamily: 'Inter24, Segoe UI, sans-serif',
      }}
    >
      <FadeInBlock justify="center">
        <GlassPanel style={{padding: '14px 18px', display: 'flex', alignItems: 'center', gap: 8}}>
          <div style={{padding: '15px 26px', color: COLORS.muted, fontSize: 25, fontWeight: 720}}>CHAOS</div>
          <div
            style={{
              padding: '15px 28px',
              borderRadius: 12,
              color: COLORS.ink,
              background: COLORS.aqua,
              fontSize: 25,
              fontWeight: 820,
              boxShadow: '0 0 28px rgba(129,234,217,0.22)',
              scale: interpolate(frame, [6, 16], [0.94, 1], {
                easing: Easing.bezier(0.16, 1, 0.3, 1),
                extrapolateLeft: 'clamp',
                extrapolateRight: 'clamp',
              }),
            }}
          >
            COZY MODE
          </div>
          <div style={{padding: '15px 22px', color: COLORS.white, fontSize: 23, fontWeight: 680}}>
            SLOWER · CLUE-DRIVEN
          </div>
        </GlassPanel>
      </FadeInBlock>
    </AbsoluteFill>
  );
};

const FinalProofTag: React.FC = () => (
  <AbsoluteFill
    style={{
      justifyContent: 'flex-end',
      padding: '0 104px 82px',
      background: 'linear-gradient(0deg, rgba(3,10,15,0.78), transparent 48%)',
      fontFamily: 'Inter24, Segoe UI, sans-serif',
    }}
  >
    <FadeInBlock>
      <GlassPanel style={{padding: '22px 28px', display: 'inline-flex', alignItems: 'center', gap: 24}}>
        <span style={{color: COLORS.white, fontSize: 31, fontWeight: 760}}>SINGLE-PLAYER GAMEPLAY</span>
        <span style={{color: COLORS.warm, fontSize: 30}}>×</span>
        <span style={{color: COLORS.teal, fontSize: 31, fontWeight: 760}}>MULTIPLAYER-LIKE BENEFITS</span>
      </GlassPanel>
    </FadeInBlock>
  </AbsoluteFill>
);

const EndCard: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        background:
          'radial-gradient(circle at 50% 46%, rgba(25,119,121,0.28), transparent 48%), linear-gradient(145deg, #07151c, #03090d)',
        alignItems: 'center',
        justifyContent: 'center',
        textAlign: 'center',
        fontFamily: 'Inter24, Segoe UI, sans-serif',
        padding: '80px 120px',
        opacity: interpolate(frame, [0, 18], [0, 1], {
          easing: Easing.bezier(0.16, 1, 0.3, 1),
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        }),
      }}
    >
      <div style={{position: 'absolute', top: 76, left: 100, right: 100, height: 1, background: 'rgba(33,231,223,0.28)'}} />
      <div
        style={{
          color: COLORS.teal,
          fontFamily: 'Spiced24, Inter24, sans-serif',
          fontSize: 132,
          lineHeight: 0.9,
          letterSpacing: 3,
          textShadow: '0 0 42px rgba(33,231,223,0.18)',
        }}
      >
        24HR LIVE
      </div>
      <div style={{marginTop: 44, color: COLORS.white, fontSize: 64, fontWeight: 770}}>
        One Apartment. Two Games.
      </div>
      <div style={{marginTop: 20, color: COLORS.muted, fontSize: 36, fontWeight: 530}}>
        Single-player gameplay. Multiplayer-like pressure.
      </div>
      <div
        style={{
          marginTop: 54,
          border: `2px solid ${COLORS.teal}`,
          borderRadius: 16,
          padding: '18px 38px',
          color: COLORS.teal,
          fontSize: 36,
          fontWeight: 820,
          letterSpacing: 8,
          boxShadow: '0 0 36px rgba(33,231,223,0.14)',
        }}
      >
        GO LIVE.
      </div>
      <div style={{position: 'absolute', bottom: 70, color: COLORS.muted, fontSize: 22, letterSpacing: 2.8}}>
        BUILT WITH CODEX + GODOT · AUDIENCE CANON WITH CHATGPT 5.6
      </div>
    </AbsoluteFill>
  );
};

const AmbientAudio: React.FC = () => {
  const {fps} = useVideoConfig();
  return (
    <>
      <Sequence from={0} durationInFrames={frameFor(9.9)} premountFor={fps}>
        <Audio
          src={media('ai-cinematic.mp4')}
          trimBefore={0}
          trimAfter={frameFor(9.9)}
          volume={(f) =>
            interpolate(f, [0, 18, frameFor(9.1), frameFor(9.85)], [0, 0.08, 0.08, 0], {
              extrapolateLeft: 'clamp',
              extrapolateRight: 'clamp',
            })
          }
        />
      </Sequence>
      <Sequence from={frameFor(121.9)} durationInFrames={frameFor(10.1)} premountFor={fps}>
        <Audio
          src={media('ai-cinematic.mp4')}
          trimBefore={0}
          trimAfter={frameFor(10)}
          volume={(f) =>
            interpolate(f, [0, 20, frameFor(8.8), frameFor(10)], [0, 0.28, 0.28, 0], {
              extrapolateLeft: 'clamp',
              extrapolateRight: 'clamp',
            })
          }
        />
      </Sequence>
    </>
  );
};

const Reel: React.FC = () => (
  <AbsoluteFill style={{backgroundColor: COLORS.ink}}>
    <FontFaces />
    <FootageTimeline />

    <Sequence from={frameFor(39.63)} durationInFrames={frameFor(3.8)} premountFor={FPS}>
      <PolishGridScene />
    </Sequence>
    <Sequence from={frameFor(43.43)} durationInFrames={frameFor(3.58)} premountFor={FPS}>
      <BuildPipelineScene />
    </Sequence>

    <Vignette />

    <Sequence from={0} durationInFrames={frameFor(4)} premountFor={FPS}>
      <HookTitle />
    </Sequence>
    <Sequence from={frameFor(11.7)} durationInFrames={frameFor(3.5)} premountFor={FPS}>
      <ChoiceOverlay />
    </Sequence>
    <Sequence from={frameFor(23.81)} durationInFrames={frameFor(4.3)} premountFor={FPS}>
      <PersonaCallout />
    </Sequence>
    <Sequence from={frameFor(28.11)} durationInFrames={frameFor(11.4)} premountFor={FPS}>
      <SignalFlow />
    </Sequence>
    <Sequence from={frameFor(56.49)} durationInFrames={frameFor(8.84)} premountFor={FPS}>
      <MetricsTag />
    </Sequence>
    <Sequence from={frameFor(65.95)} durationInFrames={frameFor(2.4)} premountFor={FPS}>
      <MemoryCallout />
    </Sequence>
    <Sequence from={frameFor(80)} durationInFrames={frameFor(3.64)} premountFor={FPS}>
      <ParasocialCallout />
    </Sequence>
    <Sequence from={frameFor(86.24)} durationInFrames={frameFor(4.11)} premountFor={FPS}>
      <VariantLabel name="COASTAL TEAL" detail="Focus · flow · creator calm" />
    </Sequence>
    <Sequence from={frameFor(90.35)} durationInFrames={frameFor(3.29)} premountFor={FPS}>
      <VariantLabel name="CHERRY LUXE" detail="Same room systems · a different identity" tone="warm" />
    </Sequence>
    <Sequence from={frameFor(97.86)} durationInFrames={frameFor(5.38)} premountFor={FPS}>
      <CozyModeTag />
    </Sequence>
    <Sequence from={frameFor(113.57)} durationInFrames={frameFor(5.83)} premountFor={FPS}>
      <FinalProofTag />
    </Sequence>
    <Sequence from={frameFor(125)} durationInFrames={frameFor(7)} premountFor={FPS}>
      <EndCard />
    </Sequence>

    <Audio src={media('voiceover.mp3')} />
    <AmbientAudio />
  </AbsoluteFill>
);

export const RemotionRoot: React.FC = () => (
  <Composition
    id="24hrLiveHighlightReel"
    component={Reel}
    durationInFrames={frameFor(DURATION_SECONDS)}
    fps={FPS}
    width={WIDTH}
    height={HEIGHT}
    defaultProps={{}}
  />
);

registerRoot(RemotionRoot);
