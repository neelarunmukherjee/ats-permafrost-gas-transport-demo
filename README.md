# ATS gas-transport 1D column examples (Imnavait Creek, Alaska)

Six example 1D soil-column cases using ATS + Alquimia/PFLOTRAN with the subsurface gas-transport PK
(O2, H2, CH4, CO2 in the gas phase, coupled to the aqueous phase by gas–water exchange).

| Example | non-permafrost column (93 cells, no freezing, 2–5 °C) | permafrost column (186 cells, seasonal freeze–thaw, SEB forcing) |
|---|---|---|
| 1. transport only, no reaction | `nonpermafrost_1_transport_only` (10 yr) | `permafrost_1_transport_only` (1 yr) |
| 2. reaction, PFLOTRAN constraint IC | `nonpermafrost_2_reaction_pflotran_ic` (4 yr) | `permafrost_2_reaction_pflotran_ic` (1 yr) |
| 3. reaction, user IC file (`.h5`) | `nonpermafrost_3_reaction_user_ic` (4 yr) | `permafrost_3_reaction_user_ic` (1 yr) |

All six examples have been run to completion with the build below.

## Layout

```
inputs/   one ATS XML per example: <name>.xml
data/     meshes, forcing, spinup and IC files, PFLOTRAN .in files and databases (shared by all examples)
run/      one folder per example: run/<name>/run.sh; ATS writes its output there
```

## Build

The examples need the gas-transport branch, not ATS master:

- amanzi `gaob/ecoon_neel_gas_diff` @ `53523964a`
- ats `gaob/ecoon_neel_gas_diff` @ `d36428b3`


## What differs between the examples

**Same in every example:**
- Aqueous species: `DOM1, O2(aq), H+, Acetate-, H2(aq), Fe++, Fe+++, CH4(aq), CO2(aq), DOM1_A-`
- Secondary species: `OH-, HCO3-, DOM1_HA(aq), Acetic_acid(aq), CO3--`
- Minerals: `SOM, Fe(OH)3`
- Gas species: `O2(gas), H2(gas), CH4(gas), CO2(gas)`

All `.in` files have the same species lists. This matters because the IC checkpoints store activity coefficients by slot.

**1. Transport only**
- Uses `data/pflotran/{sub}surface_transport_only.in`.
- There are no microbial reactions. PFLOTRAN still does the aqueous speciation.
- The XML sets the mineral volume fraction, surface area and rate constant to 0, so the minerals are inert.
- ICs come from the PFLOTRAN constraints `oc_rich` (acrotelm + catotelm) and `oc_poor` (mineral soil).
- Gas IC is atmospheric: O2 0.21, H2 5.3e-7, CH4 1.9e-6, CO2 4.25e-4.

**2. Reaction, PFLOTRAN IC**
- Uses `data/pflotran/{sub}surface_reaction.in`: 10 `MICROBIAL_REACTION`s plus SOM and Fe(OH)3 kinetics. `NONISOTHERMAL` makes the logK depend on temperature.
- ICs come from the `geochemical conditions` in the chemistry PKs, from the constraints `oc_acro`, `oc_cato` and `oc_poor`.
- Gas IC is the same atmospheric function as example 1.
- Note: with constraint initialisation, the mineral volume fraction and SSA are read from the constraint's `MINERALS` lines in the `.in`. Only the rate constant comes from the XML. So the `.in` constraints carry the same per-layer values as the XML:
  - SOM: 0.059 / 0.102 / 0.098
  - Fe(OH)3: 2.673e-4 / 1.5066e-3 / 9.9873e-3
  - SSA: 50 / 100 m²/m³

**3. Reaction, user IC file**
- Same `.in` and XML as example 2, but every chemistry-related PK reads its IC from an `.h5` file through `"restart file"`. The PKs are:
  - subsurface and surface transport
  - subsurface and surface chemistry
  - subsurface gas transport
- The `geochemical conditions` in the chemistry PKs must be removed or commented out. If they stay in, ATS initialises from the constraints and ignores the file.
- In this example the mineral volume fraction, SSA and rate constant are all taken from the XML.
- `data/ic_nonpermafrost_chemistry.h5` is the final checkpoint of the 10-yr run of `nonpermafrost_1_transport_only`.
- `data/ic_permafrost_chemistry.h5` is the final checkpoint of a 1-yr run of `permafrost_2_reaction_pflotran_ic`.
- Any ATS checkpoint written with the same species list works as an IC file.

**Permafrost only:**
- Flow, energy and snow are initialised from `data/permafrost_flow_energy_spinup.h5` (a 10-yr thermal-hydrology spinup) and `data/column_data_freezeup.h5`.
- The run is driven by `data/forcing_smoothed.h5` (smoothed Imnavait meteorology).

## Notes

- ATS sets a negative `H+` total to 0, so pH in those cells is not meaningful. In these examples it happens below the top 35 cm:
  - `nonpermafrost_2_reaction_pflotran_ic`: from year 3.5 at 0.6–0.9 m.
  - `permafrost_3_reaction_user_ic` and `permafrost_2_reaction_pflotran_ic`: during the thaw season at about 0.4–0.6 m; the cells recover by freeze-up.
- The permafrost XMLs write vis output every cycle, about 140 MB per simulated year.
- Wall time on a laptop (Debug build): about 40 min per permafrost year.

## Files in data/

```
mesh_column_nonpermafrost.exo, mesh_column_permafrost.exo
forcing_smoothed.h5, column_data_freezeup.h5, permafrost_flow_energy_spinup.h5
ic_nonpermafrost_chemistry.h5, ic_permafrost_chemistry.h5      # user IC files for example 3
pflotran/  subsurface_transport_only.in, surface_transport_only.in,
           subsurface_reaction.in, surface_reaction.in,
           db/hanford_nm_DOMacid_tune.dat (transport only), db/hanford_nm_DOMacid_cand3.dat (reaction)
```
