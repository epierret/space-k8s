# demo.ps1
param(
    [ValidateSet("ingress", "gateway", "all")]
    [string]$Phase = "all",
    [switch]$Clean
)

Write-Host "?? SPACE DISCOVERY DEMO" -ForegroundColor Cyan
Write-Host "=====================" -ForegroundColor Cyan

if ($Clean) {
    Write-Host "`n?? Nettoyage..." -ForegroundColor Yellow
    if ($Phase -eq "ingress" -or $Phase -eq "all") {
        kubectl delete -f .\phase1-ingress\ --ignore-not-found=true
    }
    if ($Phase -eq "gateway" -or $Phase -eq "all") {
        kubectl delete -f .\phase2-gateway\ --ignore-not-found=true
    }
    Write-Host "? Nettoyage terminé" -ForegroundColor Green
    exit
}

# Fonction pour tester la découverte
function Test-Discovery {
    param([string]$Phase)
    
    Write-Host "`n?? Test de découverte - Phase $Phase..." -ForegroundColor Yellow
    
    if ($Phase -eq "ingress") {
        Write-Host "`n  ?? Ingress legacy - Problèmes:" -ForegroundColor Red
        Write-Host "  ? Ne peut pas router directement vers Pluton (cross-namespace)" -ForegroundColor Red
        Write-Host "  ? Le service va inclure Pluton (déprécié) dans le load balancing" -ForegroundColor Red
        Write-Host "  ? Pas de headers d'avertissement pour les services dépréciés" -ForegroundColor Red
        Write-Host "  ? Pas de traffic splitting" -ForegroundColor Red
    }
    
    if ($Phase -eq "gateway") {
        Write-Host "`n  ? Gateway API/Cilium - Avantages:" -ForegroundColor Green
        Write-Host "  ? Route directe vers Pluton (cross-namespace via ReferenceGrant)" -ForegroundColor Green
        Write-Host "  ? Headers X-Deprecated pour avertir que Pluton est déprécié" -ForegroundColor Green
        Write-Host "  ? Traffic splitting: 60% Mars, 40% Jupiter (0% Pluton)" -ForegroundColor Green
        Write-Host "  ? Sécurité explicite avec ReferenceGrants" -ForegroundColor Green
        Write-Host "  ? Observabilité avec Cilium/Hubble" -ForegroundColor Green
    }
}

# Déploiement
if ($Phase -eq "ingress" -or $Phase -eq "all") {
    Write-Host "`n?? Déploiement Phase 1 - Ingress (Legacy)..." -ForegroundColor Cyan
    kubectl apply -f .\phase1-ingress\
    Test-Discovery "ingress"
}

if ($Phase -eq "gateway" -or $Phase -eq "all") {
    Write-Host "`n?? Déploiement Phase 2 - Gateway API/Cilium..." -ForegroundColor Cyan
    kubectl apply -f .\phase2-gateway\
    Test-Discovery "gateway"
}

Write-Host "`n?? Resources déployées:" -ForegroundColor Yellow
kubectl get crd,rockets,planets,gateway,httproute,referencegrant --all-namespaces 2>$null

Write-Host "`n? Démo prête!" -ForegroundColor Green
Write-Host "Pour tester: kubectl port-forward ... (ou utilisez votre ingress/gateway)"
