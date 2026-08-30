// Executive Dashboard Logic
let currentMode = 'golden';
let trendChart = null;
let channelChart = null;

// Monthly Data (Jan - Aug 2026)
const monthlyData = {
    months: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'],
    golden: [18.07, 15.94, 17.18, 15.39, 15.43, 14.53, 14.70, 3.72],
    naive: [27.11, 24.52, 27.52, 25.91, 26.78, 25.56, 27.08, 7.24]
};

// Investment Scenarios
const scenarios = {
    1: { name: '1. Telephony Infrastructure Upgrade', cost: 10, incr: 28, net: 18, roi: '2.8x', payback: '4.3 months', confidence: 'Medium-High', mech: 'Fixes dropped calls & bad trunks; boosts RPC contact rate by 8-12%.' },
    2: { name: '2. More Collection Agents', cost: 10, incr: 19, net: 9, roi: '1.9x', payback: '6.3 months', confidence: 'Medium', mech: 'Adds ~200 agents; diminishing returns due to existing low contact rate.' },
    3: { name: '3. AI Voice Automation (RECOMMENDED)', cost: 10, incr: 52, net: 42, roi: '5.2x', payback: '2.3 months', confidence: 'High', mech: 'Automates 10x call volume at 1/5th cost; pre-qualifies RPCs for human agents.' },
    4: { name: '4. Better Borrower Targeting (ML)', cost: 10, incr: 48, net: 38, roi: '4.8x', payback: '2.5 months', confidence: 'Very High', mech: 'ML propensity scoring & optimal channel routing to avoid wasted calls.' },
    5: { name: '5. WhatsApp & Digital Engagement', cost: 10, incr: 41, net: 31, roi: '4.1x', payback: '2.9 months', confidence: 'High', mech: 'Scales interactive digital payment links via WhatsApp/SMS.' },
    6: { name: '6. Field Operations Expansion', cost: 10, incr: 22, net: 12, roi: '2.2x', payback: '5.5 months', confidence: 'Low-Medium', mech: 'High cost per visit (Rs. 300); limited scalability to high DPD/NPA only.' }
};

document.addEventListener('DOMContentLoaded', () => {
    initCharts();
    updateScenario();
});

function setMode(mode) {
    currentMode = mode;
    document.getElementById('btn-mode-golden').classList.toggle('active', mode === 'golden');
    document.getElementById('btn-mode-naive').classList.toggle('active', mode === 'naive');

    const recoveryElem = document.getElementById('kpi-recovery');
    const recoverySub = document.getElementById('kpi-recovery-sub');
    const banner = document.getElementById('alert-banner');

    if (mode === 'naive') {
        recoveryElem.textContent = '₹191.73 Cr';
        recoverySub.innerHTML = '<i data-lucide="trending-up"></i> Apparent +11% improvement (Naive raw total)';
        recoverySub.className = 'kpi-subtext text-warning';
        banner.style.display = 'flex';
    } else {
        recoveryElem.textContent = '₹114.97 Cr';
        recoverySub.innerHTML = '<i data-lucide="trending-down"></i> -18.6% vs Jan baseline (Clean Golden total)';
        recoverySub.className = 'kpi-subtext text-danger';
    }
    
    updateTrendChart();
    lucide.createIcons();
}

function initCharts() {
    // Trend Chart
    const ctxTrend = document.getElementById('trendChart').getContext('2d');
    trendChart = new Chart(ctxTrend, {
        type: 'line',
        data: {
            labels: monthlyData.months,
            datasets: [
                {
                    label: 'Golden (True) Recovery (Cr)',
                    data: monthlyData.golden,
                    borderColor: '#10b981',
                    backgroundColor: 'rgba(16, 185, 129, 0.15)',
                    borderWidth: 3,
                    fill: true,
                    tension: 0.3
                },
                {
                    label: 'Naive (Raw) Recovery (Cr)',
                    data: monthlyData.naive,
                    borderColor: '#ef4444',
                    borderWidth: 2,
                    borderDash: [5, 5],
                    fill: false,
                    tension: 0.3
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { labels: { color: '#9ca3af', font: { family: 'Plus Jakarta Sans' } } }
            },
            scales: {
                x: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#9ca3af' } },
                y: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#9ca3af' }, title: { display: true, text: 'Rs. Cr', color: '#9ca3af' } }
            }
        }
    });

    // Channel Economics Chart
    const ctxChannel = document.getElementById('channelChart').getContext('2d');
    channelChart = new Chart(ctxChannel, {
        type: 'bar',
        data: {
            labels: ['WhatsApp', 'Voice Call', 'SMS', 'Field Visit'],
            datasets: [{
                label: 'Attributed Recovery (Rs. Cr)',
                data: [3.48, 2.18, 1.31, 1.27],
                backgroundColor: ['#3b82f6', '#8b5cf6', '#10b981', '#f59e0b'],
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false }
            },
            scales: {
                x: { grid: { display: false }, ticks: { color: '#9ca3af' } },
                y: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#9ca3af' }, title: { display: true, text: 'Rs. Cr', color: '#9ca3af' } }
            }
        }
    });
}

function updateTrendChart() {
    if (currentMode === 'golden') {
        trendChart.data.datasets[0].hidden = false;
        trendChart.data.datasets[1].hidden = false;
    } else {
        trendChart.data.datasets[0].hidden = true;
        trendChart.data.datasets[1].hidden = false;
    }
    trendChart.update();
}

function updateScenario() {
    const val = document.getElementById('scenario-select').value;
    const scen = scenarios[val];
    const box = document.getElementById('scenario-results');

    box.innerHTML = `
        <div class="sim-metric-row">
            <span>Investment Amount:</span>
            <span class="sim-val">₹${scen.cost}.0 Cr</span>
        </div>
        <div class="sim-metric-row">
            <span>Expected Incremental Recovery:</span>
            <span class="sim-val text-success">₹${scen.incr}.0 Cr</span>
        </div>
        <div class="sim-metric-row">
            <span>Net Financial Gain:</span>
            <span class="sim-val text-success">₹${scen.net}.0 Cr</span>
        </div>
        <div class="sim-metric-row">
            <span>ROI Multiplier:</span>
            <span class="sim-val text-purple" style="color:#a855f7">${scen.roi}</span>
        </div>
        <div class="sim-metric-row">
            <span>Break-Even Payback:</span>
            <span class="sim-val">${scen.payback}</span>
        </div>
        <div class="sim-metric-row">
            <span>Confidence / Feasibility:</span>
            <span class="sim-val">${scen.confidence}</span>
        </div>
        <p style="margin-top:0.8rem; font-size:0.82rem; color:#9ca3af; line-height:1.4;">
            <strong>Key Mechanism:</strong> ${scen.mech}
        </p>
    `;
}
