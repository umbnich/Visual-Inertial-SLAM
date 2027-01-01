-- Parole cercate (in minuscolo) nei tag e nel nome dell'abilita' che ha ucciso.
-- Sono ipotesi da correggere con il registro della fase 2. Vince la prima categoria che combacia.
return {
    { tipo = 'esplosivo', parole = { 'grenade', 'explos', 'detonat', 'rocket', 'mortar', 'thermal' } },
    { tipo = 'corpo_a_corpo', parole = { 'melee', 'lightsaber', 'saber', 'vibro', 'punch' } },
    { tipo = 'forza', parole = { '.force', 'force_', 'forcepush', 'forcepull', 'jedi' } },
    { tipo = 'cecchino', parole = { 'sniper', 'marksman' } },
    { tipo = 'fuoco', parole = { 'rifle', 'pistol', 'blaster', 'ranged', 'shoot', 'shot', 'carbine', 'cannon' } },
}
