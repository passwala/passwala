import React from 'react';
import './SplashScreen.css';

const SplashScreen = () => {
  return (
    <div className="splash-screen">
      <div className="splash-content animate-fade-in-up">
        {/* Full logo — no cropping, no colored box */}
        <div className="splash-logo-wrap">
          <img src="/logo.png" alt="Passwala" className="splash-logo-img" />
        </div>
        <p className="splash-tagline">"Your Neighborhood, Powered by AI"</p>
        {/* Animated loading bar */}
        <div className="splash-loading-bar">
          <div className="splash-loading-fill" />
        </div>
      </div>
    </div>
  );
};

export default SplashScreen;
