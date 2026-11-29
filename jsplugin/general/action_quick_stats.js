// ---------------------------------------------------------------------------

JSAction_QuickStats = {
  // Fork: statistics for other actions. Spirit's Resync actions
  // (action_resync.js) call JSAction_QuickStats.run() and read minBlank,
  // maxRs and minDuration; VSS 2's file had no run(), so every Resync
  // action stopped with "JSAction_QuickStats.run is not a function".
  // Returns null when there is no subtitle.
  run : function() {
    var sub = VSSCore.GetFirst();
    if (sub == null) {
      return null;
    }
    var stats = { count : 0, minBlank : Infinity, maxRs : 0,
      minDuration : Infinity, maxDuration : 0 };
    var prev = null;
    while (sub != null) {
      var d = sub.Stop - sub.Start;
      var rs = Common.getReadingSpeed(sub);
      stats.count++;
      if (d < stats.minDuration) stats.minDuration = d;
      if (d > stats.maxDuration) stats.maxDuration = d;
      if (rs > stats.maxRs) stats.maxRs = rs;
      if (prev != null && sub.Start - prev.Stop < stats.minBlank) {
        stats.minBlank = sub.Start - prev.Stop;
      }
      prev = sub;
      sub = VSSCore.GetNext(sub);
    }
    return stats;
  },

  onExecute : function() {
    var subCount = VSSCore.GetSubCount();
    ScriptLog('--- Quick stats ----------');
    ScriptLog('Subtitle count : ' + subCount);
    
    if(subCount > 0) {
    
      // Table to store results
      var rsArray = new Array(RSDef.length);
      for (var i = 0; i < rsArray.length; i++) {
        rsArray[i] = 0;
      }
      
      // Iterate over all subtitles to collect stats
      var sub = VSSCore.GetFirst();
      while (sub != null) {
        var rs = getReadingSpeed(sub);
        var rsIdx = getReadingSpeedIndex(rs);
        rsArray[rsIdx]++;
        sub = VSSCore.GetNext(sub);
      }
      
      // Display results
      for (var i = 0; i < rsArray.length; i++) {
        var rsCount = rsArray[i];
        var rsCountPercent = (rsCount * 100) / subCount;
        ScriptLog(RSDef[i].text + ' = ' + decimal1Round(rsCountPercent)
        	+ '% (' + rsCount + ')');
      }
      
    }
    
    ScriptLog('---');
  }
};

VSSCore.RegisterJavascriptAction('JSAction_QuickStats', 'Quick stats', 'Ctrl+M');

// ---------------------------------------------------------------------------