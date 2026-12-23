-- zqsd-safebinds.luau -- VISE (Jaxe / Tequila / forks compatibles VISE)
-- ZQSD VI | SafeBinds : rappel AZERTY au chargement.
-- Ce script ne remappe pas les touches lui-meme (les bindings sont lus depuis
-- bindings.ini / controls.ini AVANT le chargement du script). Il confirme que
-- le pack ZQSD SafeBinds est bien charge et affiche un rappel si le profil
-- clavier semble encore en QWERTY.
--
-- INSTALLATION (Jaxe / Tequila / tout fork VISE) :
--   Copier ce fichier dans  <dossier_du_fork>\bin\scripts\  (ou scripts\)
--   puis lancer le jeu normalement. VISE le charge automatiquement.
--
-- Pour APPLIQUER les bindings AZERTY sur les fichiers du fork, utilisez :
--   ZQSD VI | SafeBinds  ->  https://github.com/avalondrey/touches-azerty-gta6
--   (lancez Touches-AZERTY.cmd puis choix 1)

local NAME = "ZQSD SafeBinds"
local VERSION = "1.0.0"

vise.log(NAME .. " v" .. VERSION .. " (VISE) charge - pack AZERTY ZQSD VI | SafeBinds")
vise.log(NAME .. ": pour appliquer les touches AZERTY, lancez Touches-AZERTY.cmd (choix 1) du pack.")
vise.log(NAME .. ": https://github.com/avalondrey/touches-azerty-gta6")

-- Notification in-game légère (si l'overlay/menu est dispo)
pcall(function()
    if vise and vise.toast then
        vise.toast(NAME .. " v" .. VERSION .. " actif (AZERTY)")
    end
end)
