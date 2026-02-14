let health = 100;
let armor = 100;

function updateHealth() {
    for (let i = 0; i < 4; i++) {
        const segStartHealth = i * 25;
        const segHealth = Math.max(0, Math.min(25, health - segStartHealth));
        const fillPercentage = (segHealth / 25) * 100;
        const fill = document.getElementById(`health-seg-${i}`);
        if (fill) fill.style.width = fillPercentage + '%';
    }
}

function updateArmor() {
    for (let i = 0; i < 4; i++) {
        const segStartArmor = i * 25;
        const segArmor = Math.max(0, Math.min(25, armor - segStartArmor));
        const fillPercentage = (segArmor / 25) * 100;
        const fill = document.getElementById(`armor-seg-${i}`);
        if (fill) fill.style.width = fillPercentage + '%';
    }
}

const ticker = document.getElementById('ticker-text');
let currentTickerText = "STW FIGHT";
const discordLink = "discord.gg/stw";

function startTicker() {
    if (!ticker) return;
    setInterval(() => {
        ticker.classList.add('ticker-slide-up');
        setTimeout(() => {
            currentTickerText = (currentTickerText === "STW FIGHT") ? discordLink : "STW FIGHT";
            ticker.textContent = currentTickerText;
            ticker.style.transition = 'none';
            ticker.style.transform = 'skewX(-10deg) translateY(100%)';
            ticker.style.opacity = '0';
            ticker.offsetHeight; 
            ticker.style.transition = 'transform 0.8s cubic-bezier(0.22, 1, 0.36, 1), opacity 0.8s cubic-bezier(0.22, 1, 0.36, 1)';
            ticker.style.transform = 'skewX(-10deg) translateY(0)';
            ticker.style.opacity = '1';
            ticker.classList.remove('ticker-slide-up');
        }, 800);
    }, 5000);
}

window.addEventListener('message', function(event) {
    const data = event.data || {};
    if (data.action === 'updateStatus') {
        if (typeof data.health !== 'undefined') {
            health = Math.max(0, Math.min(100, parseInt(data.health) || 0));
            updateHealth();
        }
        if (typeof data.armor !== 'undefined') {
            armor = Math.max(0, Math.min(100, parseInt(data.armor) || 0));
            updateArmor();
        }
        if (typeof data.name === 'string') {
            document.getElementById('playerName').textContent = data.name;
        }
        if (typeof data.id !== 'undefined') {
            document.getElementById('playerId').textContent = '#' + String(data.id);
        }
        if (typeof data.avatar === 'string' && data.avatar.length > 0) {
            document.getElementById('avatarImage').src = data.avatar;
        }
        
        const ammoContainer = document.getElementById('ammoContainer');
        if (data.hasWeapon) {
            ammoContainer.classList.add('show');
            document.getElementById('ammoClip').textContent = String(data.clip || 0);
            document.getElementById('ammoReserve').textContent = String(data.reserve || 0);
            if (data.weaponName) {
                document.getElementById('weaponImage').src = `https://cfx-nui-qb-inventory/html/images/${data.weaponName}.png`;
            }
        } else {
            ammoContainer.classList.remove('show');
        }
    } else if (data.action === 'display') {
        const container = document.querySelector('.main-container');
        if (data.value) {
            container.classList.add('show');
        } else {
            container.classList.remove('show');
        }
    }
});

updateHealth();
updateArmor();
startTicker();
