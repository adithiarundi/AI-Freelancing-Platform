<?php //Member 01: Teesha Udari
require_once __DIR__.'/../includes/functions.php';
if(current_user()) redirect(role_home(current_role()));
?>

<html>
    <head>
        <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
        <meta name="theme-color" content="#111621">
        <meta name="description" content="Connect organizations with skilled AI freelancers and bring intelligent ideas to life.">
        <title>AI Freelancing Platform</title>
        <link rel="stylesheet" href="css/style.css">
    </head>
    <body class="hero-page">
        <div class="intro-overlay" id="introOverlay" aria-hidden="true">
            <div class="intro-frame"><div class="intro-logo">AI.</div>
        </div>
        <div class="intro-caption">Intelligence in motion</div></div>
        <header class="hero-nav">
            <a class="brand-mark" href="index.php">
            <span class="brand-symbol">AI</span> AI Freelancing Platform</a>
            <div class="hero-nav-actions">
                <a href="login.php">Sign in</a>
                <a class="primary" href="register.php">Get started&nbsp; ↗</a>
            </div>
        </header>
        <section class="hero">
            <div class="hero-particles" aria-hidden="true">
                <i class="particle" style="left:8%;top:20%"></i><i class="particle" style="left:45%;top:12%;animation-delay:-2s"></i><i class="particle" style="left:72%;top:75%;animation-delay:-4s"></i>
                <i class="particle" style="left:18%;top:78%;animation-delay:-1s"></i><i class="particle" style="left:90%;top:35%;animation-delay:-3s"></i>
            </div>
            <div class="hero-copy">
                <span class="eyebrow"><i></i> THE FUTURE OF AI COLLABORATION</span>
                <h1>Ideas meet<br><span>intelligence.</span></h1>
                <p>A focused space where organizations find exceptional AI talent, and skilled freelancers turn complex challenges into meaningful solutions.</p>
                <div class="hero-cta"><a class="button" href="register.php">Start building&nbsp; ↗</a>
                    <a class="button secondary" href="login.php">Explore your workspace</a>
                </div>
                <div class="hero-note">One platform. Four perspectives. Limitless possibilities.</div>
            </div>
            <div class="hero-art" aria-label="Abstract animated glass AI emblem">
                <div class="art-glow"></div>
                <div class="orbit"></div>
                <div class="orbit two"></div>
                <div class="glass-core">
                    <div class="core-logo">
                        <svg viewBox="0 0 120 120" fill="none" aria-hidden="true">
                            <path class="network-ring" d="M60 10 103 35v50L60 110 17 85V35L60 10Z"/>
                            <path class="network-line" d="M60 60 60 25M60 60 91 42M60 60 91 78M60 60 60 95M60 60 29 78M60 60 29 42"/>
                            <circle class="network-node center" cx="60" cy="60" r="10"/>
                            <circle class="network-node" cx="60" cy="25" r="6"/>
                            <circle class="network-node" cx="91" cy="42" r="6"/>
                            <circle class="network-node" cx="91" cy="78" r="6"/>
                            <circle class="network-node" cx="60" cy="95" r="6"/>
                            <circle class="network-node" cx="29" cy="78" r="6"/>
                            <circle class="network-node" cx="29" cy="42" r="6"/>
                        </svg>
                    </div>
                </div>
                <div class="float-chip chip-one">✦ AI talent network</div>
                <div class="float-chip chip-two">◈ Ideas → Impact</div>
                <div class="float-chip chip-three">◎ Built for collaboration</div>
                <div class="hero-signal signal-one">
                    <span class="signal-dot"></span>
                    <span><b>Talent connected</b><small>Skills meet opportunity</small></span>
                </div>
                <div class="hero-signal signal-two">
                    <span class="signal-bars"><i></i><i></i><i></i><i></i></span>
                    <span><b>Ideas in motion</b><small>From brief to breakthrough</small></span>
                </div>
            </div>
        </section>
        <section class="section">
             <div class="section-heading reveal">
                <span class="eyebrow">A smarter way to work</span>
                <h2>Everything connected.<br>Every role empowered.</h2>
                <p>From discovering opportunities to delivering projects, every step has a place in one connected ecosystem.</p>
            </div>
            <div class="feature-grid">
                <article class="feature-card reveal">
                    <div class="feature-icon">⌘</div>
                    <h3>Find the right talent</h3>
                    <p>Discover AI specialists, explore their skills and services, and connect expertise with real project needs.</p>
                </article>
                <article class="feature-card reveal">
                    <div class="feature-icon">✳</div>
                    <h3>Turn briefs into projects</h3>
                    <p>Define requirements, set budgets and deadlines, and receive proposals from qualified freelancers.</p>
                </article>
                <article class="feature-card reveal">
                    <div class="feature-icon">◫</div>
                    <h3>Keep work in motion</h3>
                    <p>Manage accepted projects, monitor progress, record payments and complete work with clarity.</p>
                </article>
                <article class="feature-card reveal">
                    <div class="feature-icon">⌁</div>
                    <h3>Build trusted outcomes</h3>
                    <p>Share reviews, ratings and feedback that help strengthen the AI professional community.</p>
                </article>
                <article class="feature-card reveal">
                    <div class="feature-icon">⟁</div>
                    <h3>Stay informed</h3>
                    <p>Role-specific workspaces provide the information and tools each participant needs.</p>
                </article>
                <article class="feature-card reveal">
                    <div class="feature-icon">▤</div>
                    <h3>See the bigger picture</h3>
                    <p>Administrative and management tools support platform oversight and performance reporting.</p>
                </article>
            </div>
        </section>
        <section class="steps-band">
            <span class="eyebrow">From possibility to progress</span>
            <h2>Your next AI collaboration<br>starts here.</h2>
            <p>Three simple steps bring the right people and projects together.</p>
            <div class="steps">
                <div class="step"><b>01 / DISCOVER</b>
                    <h3>Explore opportunities</h3>
                    <p>Browse projects, skills and AI services that match your goals.</p>
                </div>
                <div class="step"><b>02 / CONNECT</b>
                    <h3>Make the connection</h3>
                    <p>Submit proposals or select the expertise your project needs.</p>
                </div>
                <div class="step"><b>03 / DELIVER</b>
                    <h3>Make an impact</h3>
                    <p>Track progress, complete assignments and build your reputation.</p>
                </div>
            </div>
            <div style="margin-top:34px">
                <a class="button" href="register.php">Create your account&nbsp; ↗</a>
            </div>
        </section>
        <footer class="landing-footer"><span>© <?=date('Y')?> AI Freelancing Platform</span>
        <span>Intelligence in motion.</span><span><a href="login.php">Sign in</a> &nbsp;·&nbsp; 
        <a href="register.php">Create account</a></span></footer>
        <script src="js/script.js" defer></script>
    </body>
</html>

