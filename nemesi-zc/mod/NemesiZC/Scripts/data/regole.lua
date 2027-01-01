return {
    probabilita_base = 0.15,
    bonus_ultimo = 0.15,        -- ucciso per ultimo
    bonus_mai_colpito = 0.15,   -- non ci ha mai colpito
    missioni_garanzia = 8,
    ritorno_min = 2, ritorno_max = 3,
    ritorna_in_missioni_di_trama = true,
    scontro_finale = 3,
    gradi = { 'Superstite', 'Cacciatore', 'Nemesi' },
    contromisura_per_attacco = {
        esplosivo = 'corazza', cecchino = 'fumogeni', corpo_a_corpo = 'contrattacco',
        fiancheggiamento = 'guardie', forza = 'congegno',
    },
    ordine_contromisure = { 'corazza', 'fumogeni', 'contrattacco', 'guardie', 'congegno' },
    attenuazione_debolezza = 0.5,
    rancore_iniziale = 1,
    rispetto_reclutamento = 3,
    rispetto_max_per_scontro = 1,   -- con 3 scontri, serve giocarli bene tutti
    arrivo_recluta_min = 1, arrivo_recluta_max = 2,
    rancore_tradimento = 3, indizi_minimi = 2,
    probabilita_indizio = 0.5, probabilita_tradimento = 0.35,
    -- Come il modo di sconfiggerla cambia i valori nascosti.
    effetti = {
        corpo_a_corpo = { rispetto = 1 }, cecchino = { rancore = 1 }, esplosivo = { rancore = 1 },
        fiancheggiamento = { rispetto = 1 }, forza = { rancore = 1 },
        umiliazione = 1, ha_abbattuto_operativo = -1,
    },
}
