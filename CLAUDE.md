# lex-cognitive-telescope

**Level 3 Leaf Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-agentic/CLAUDE.md`
- **Gem**: `lex-cognitive-telescope`
- **Version**: 0.1.0
- **Namespace**: `Legion::Extensions::CognitiveTelescope`

## Purpose

Models cognitive attention as a telescope — a directional, adjustable instrument that zooms in for detailed focus or zooms out for wide situational awareness. Each telescope has a lens type, aperture, and magnification that together determine field of view and clarity. Observations are recorded as structured results capturing detail level and distance. This models the tradeoff between depth of focus (fine-grained analysis) and breadth of awareness (situational scanning).

## Gem Info

- **Gemspec**: `lex-cognitive-telescope.gemspec`
- **Require**: `lex-cognitive-telescope`
- **Ruby**: >= 3.4
- **License**: MIT
- **Homepage**: https://github.com/LegionIO/lex-cognitive-telescope

## File Structure

```
lib/legion/extensions/cognitive_telescope/
  version.rb
  helpers/
    constants.rb           # Lens types, observation modes, clarity/distance labels, bounds
    telescope.rb           # Telescope class — one attention instrument
    observation.rb         # Observation class — one recorded attention event
    observatory_engine.rb  # ObservatoryEngine — registry and operations
  runners/
    cognitive_telescope.rb  # Runner module — public API (extend self)
  client.rb
```

## Key Constants

| Constant | Value | Meaning |
|---|---|---|
| `MAX_TELESCOPES` | 100 | Hard cap on telescopes (raises if exceeded) |
| `MAX_OBSERVATIONS` | 500 | Observation log cap (raises if exceeded) |
| `BASE_MAGNIFICATION` | 1.0 | Minimum magnification |
| `MAX_MAGNIFICATION` | 100.0 | Maximum magnification |
| `FIELD_OF_VIEW_BASE` | 1.0 | Base field of view (divided by magnification) |
| `ATMOSPHERIC_DISTORTION` | 0.1 | Clarity reduction coefficient at low magnification |

`LENS_TYPES`: `[:refractor, :reflector, :catadioptric, :radio, :adaptive]`

`OBSERVATION_MODES`: `[:survey, :focused, :tracking, :spectral]` (defined, not enforced)

Clarity labels: `0.85+` = `:crystal`, `0.65..0.85` = `:clear`, `0.45..0.65` = `:hazy`, `0.25..0.45` = `:blurry`, `<0.25` = `:blind`

Distance labels: `0.85+` = `:cosmic`, `0.65..0.85` = `:deep`, `0.4..0.65` = `:medium`, `0.2..0.4` = `:near`, `<0.2` = `:myopic`

## Key Classes

### `Helpers::Telescope`

One attention instrument.

- `zoom_in!(factor)` — multiplies magnification by factor; clamped to `[BASE, MAX]`
- `zoom_out!(factor)` — divides magnification by factor
- `field_of_view` — `FIELD_OF_VIEW_BASE / magnification * aperture`; wider aperture + lower magnification = wider field
- `clarity` — `aperture * (1 - ATMOSPHERIC_DISTORTION / magnification.clamp(1,10))`; higher aperture = clearer
- `focus!(target_distance)` — sets `@focal_distance` (0.0..1.0); no effect on clarity calculation
- `enable_tracking!` / `disable_tracking!` — toggle tracking flag
- `deep_field?` — magnification >= 50.0
- `wide_field?` — magnification <= 5.0
- `sharp?` — clarity >= 0.8; `blurry?` — clarity < 0.3
- `clarity_label` — one of the `CLARITY_LABELS` values

### `Helpers::Observation`

One recorded attention event.

- `detail_level` — computed as `(magnification / MAX_MAGNIFICATION) * (1 - distance)`; higher magnification + closer = more detail
- `significant?` — detail_level >= 0.7
- `faint?` — detail_level < 0.3
- `distance_label` — one of the `DISTANCE_LABELS` values

### `Helpers::ObservatoryEngine`

Registry for telescopes and observation log.

- `create_telescope(...)` — raises if at `MAX_TELESCOPES`
- `zoom_in(telescope_id:, factor:)` / `zoom_out(telescope_id:, factor:)` — delegates to telescope
- `focus_telescope(telescope_id:, target_distance:)` — delegates to `focus!`
- `observe(telescope_id:, target:, distance:)` — raises if observation log at cap; records at current magnification
- `survey_mode!(telescope_id:)` — zooms out to `BASE_MAGNIFICATION`
- `deep_focus!(telescope_id:)` — zooms in to `MAX_MAGNIFICATION`
- `significant_observations` — observations with detail_level >= 0.7
- `observatory_report` — total counts, avg detail, deepest observation, widest telescope

## Runners

Module: `Legion::Extensions::CognitiveTelescope::Runners::CognitiveTelescope` (uses `extend self`)

| Runner | Key Args | Returns |
|---|---|---|
| `create_telescope` | `lens_type:`, `aperture:`, `magnification:`, `tracking:` | `{ success:, telescope: }` |
| `zoom_in` | `telescope_id:`, `factor:` | `{ success:, telescope: }` |
| `zoom_out` | `telescope_id:`, `factor:` | `{ success:, telescope: }` |
| `observe` | `telescope_id:`, `target:`, `distance:` | `{ success:, observation: }` |
| `focus` | `telescope_id:`, `target_distance:` | `{ success:, telescope: }` |
| `survey_mode` | `telescope_id:` | `{ success:, telescope: }` (zooms to base) |
| `deep_focus` | `telescope_id:` | `{ success:, telescope: }` (zooms to max) |
| `list_observations` | `significant_only:` | `{ success:, observations:, count: }` |
| `observatory_status` | — | `{ success:, report: }` |

All runners accept optional `engine:` keyword. Invalid lens type raises `ArgumentError`, caught by runner.

## Integration Points

- No actors defined; telescope state is driven by external calls
- Can model attention in `lex-tick`'s `sensory_processing` phase — different telescopes for different domains
- `survey_mode` / `deep_focus` correspond to diffuse vs. focused attention states
- All state is in-memory per `ObservatoryEngine` instance

## Development Notes

- `OBSERVATION_MODES` is defined but not used in the current implementation
- `focal_distance` is stored on the telescope but does not affect `clarity` or observation `detail_level`
- `survey_mode!` zooms out by dividing current magnification by itself — result is always `BASE_MAGNIFICATION`
- Observation log has a hard cap (`MAX_OBSERVATIONS`) with a raise, unlike most other extensions which use ring buffers
- `widest_telescope` returns the telescope with the lowest magnification (not the largest aperture)
