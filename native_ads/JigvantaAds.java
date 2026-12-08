package com.godot.game;

import android.app.Activity;
import android.os.SystemClock;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;
import com.huawei.hms.ads.*;
import com.huawei.hms.ads.banner.BannerView;

public final class JigvantaAds extends GodotPlugin {
    private static final String TAG = "JigvantaAds";
    private static final String BANNER = "f63j2bmqfk";
    private static final String INTERSTITIAL = "x8durrjr1v";
    private BannerView banner;
    private InterstitialAd interstitial;
    private View gameContainer;
    private boolean initialized, enabled, wanted, loaded, paused, destroyed, showing, reserve;
    private String screen = "";
    private int completed, originalMargin;
    private long lastInterstitial = SystemClock.elapsedRealtime(), lastBannerRequest, lastInterstitialRequest;
    public JigvantaAds(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "JigvantaAds"; }

    private AdParam request() {
        return new AdParam.Builder()
          .setTagForChildProtection(TagForChild.TAG_FOR_CHILD_PROTECTION_TRUE)
          .setTagForUnderAgeOfPromise(UnderAge.PROMISE_TRUE)
          .setNonPersonalizedAd(NonPersonalizedAd.ALLOW_NON_PERSONALIZED)
          .setAdContentClassification(ContentClassification.AD_CONTENT_CLASSIFICATION_W)
          .build();
    }
    private boolean initialize() {
        if (initialized) return true;
        Activity a = getActivity();
        if (!enabled || a == null || a.isFinishing() || destroyed) return false;
        try {
            HwAds.init(a.getApplicationContext());
            HwAds.setRequestOptions(HwAds.getRequestOptions().toBuilder()
              .setTagForChildProtection(TagForChild.TAG_FOR_CHILD_PROTECTION_TRUE)
              .setTagForUnderAgeOfPromise(UnderAge.PROMISE_TRUE)
              .setNonPersonalizedAd(NonPersonalizedAd.ALLOW_NON_PERSONALIZED)
              .setAdContentClassification(ContentClassification.AD_CONTENT_CLASSIFICATION_W).build());
            initialized = true;
            return true;
        } catch (RuntimeException | LinkageError e) { Log.w(TAG,"Ads unavailable",e); return false; }
    }
    private int dp(Activity a,int n) { return Math.round(n*a.getResources().getDisplayMetrics().density); }
    private void updateBanner() {
        if (banner == null || gameContainer == null) return;
        boolean visible;
        ViewGroup.LayoutParams lp = gameContainer.getLayoutParams();
        if (!(lp instanceof FrameLayout.LayoutParams)) { banner.setVisibility(View.GONE); return; }
        FrameLayout.LayoutParams fl = (FrameLayout.LayoutParams) lp;
        Activity a = getActivity();
        if(a==null) return;
        // Do not resize an active puzzle when ad availability changes.
        if (!enabled || destroyed) reserve=false;
        else if ("home".equals(screen)) reserve=loaded;
        visible = enabled && wanted && loaded && !paused && !showing && !destroyed && reserve;
        int desired = originalMargin + (reserve ? dp(a,66) : 0);
        if(fl.bottomMargin!=desired) { fl.bottomMargin=desired; gameContainer.setLayoutParams(fl); }
        banner.setVisibility(visible ? View.VISIBLE : View.GONE);
    }
    private void ensureBanner() {
        if (!enabled || !wanted || paused || destroyed || !initialize()) return;
        Activity a=getActivity();
        if(a==null) return;
        try {
            if(banner==null) {
                int id=a.getResources().getIdentifier("godot_fragment_container","id",a.getPackageName());
                View game=a.findViewById(id);
                if (game==null || !(game.getParent() instanceof FrameLayout) || !(game.getLayoutParams() instanceof FrameLayout.LayoutParams)) { Log.w(TAG,"Godot container unavailable; banner skipped"); return; }
                View content=(View)game.getParent();
                if(content.getWidth()>0 && content.getWidth()<dp(a,320)) return;
                gameContainer=game;
                originalMargin=((FrameLayout.LayoutParams)game.getLayoutParams()).bottomMargin;
                banner=new BannerView(a);
                banner.setAdId(BuildConfig.DEBUG ? "testw6vs28auh3" : BANNER);
                banner.setBannerAdSize(BannerAdSize.BANNER_SIZE_320_50);
                banner.setVisibility(View.GONE);
                FrameLayout.LayoutParams p=new FrameLayout.LayoutParams(dp(a,320),dp(a,50),Gravity.BOTTOM|Gravity.CENTER_HORIZONTAL);
                p.bottomMargin=dp(a,8);
                ((FrameLayout)content).addView(banner,p);
                banner.setAdListener(new AdListener(){
                    @Override public void onAdLoaded(){ runOnUiThread(()->{loaded=true;updateBanner();}); }
                    @Override public void onAdFailed(int code){ runOnUiThread(()->{loaded=false;updateBanner();Log.i(TAG,"Banner unavailable: "+code);}); }
                    @Override public void onAdClosed(){ runOnUiThread(()->{loaded=false;updateBanner();}); }
                });
            }
            long now=SystemClock.elapsedRealtime();
            if(!loaded && (lastBannerRequest==0 || now-lastBannerRequest>=60000)){
                lastBannerRequest=now; banner.loadAd(request());
            }
            updateBanner();
        } catch(RuntimeException | LinkageError e){ loaded=false;updateBanner();Log.w(TAG,"Banner unavailable",e); }
    }
    private void preload() {
        if(!enabled || paused || destroyed || !initialize()) return;
        Activity a=getActivity(); if(a==null) return;
        try {
            if(interstitial==null){
                interstitial=new InterstitialAd(a);
                interstitial.setAdId(BuildConfig.DEBUG ? "teste9ih9j0rc3" : INTERSTITIAL);
                interstitial.setAdListener(new AdListener(){
                    @Override public void onAdClosed(){runOnUiThread(()->{showing=false;interstitial=null;updateBanner();});}
                    @Override public void onAdFailed(int code){Log.i(TAG,"Interstitial unavailable: "+code);}
                });
            }
            long now=SystemClock.elapsedRealtime();
            if(!interstitial.isLoaded() && !interstitial.isLoading() && (lastInterstitialRequest==0 || now-lastInterstitialRequest>=60000)){
                lastInterstitialRequest=now;interstitial.loadAd(request());
            }
        } catch(RuntimeException | LinkageError e){Log.w(TAG,"Interstitial unavailable",e);}
    }
    @UsedByGodot public void setEnabled(boolean allowed) {
        runOnUiThread(()->{
            enabled=allowed;
            if(!enabled){
                wanted=false; completed=0; loaded=false; updateBanner();
                if(banner!=null){
                    if(banner.getParent() instanceof ViewGroup)((ViewGroup)banner.getParent()).removeView(banner);
                    banner.destroy();banner=null;
                }
                interstitial=null; gameContainer=null; lastBannerRequest=0; lastInterstitialRequest=0;
            }
        });
    }
    @UsedByGodot public void setScreen(String next) {
        runOnUiThread(()->{
            screen=next;
            wanted=enabled&&("home".equals(next)||"classic_game".equals(next));
            if(wanted){ensureBanner();preload();} else updateBanner();
        });
    }
    @UsedByGodot public void puzzleCompleted(){
        runOnUiThread(()->{
            if(!enabled || !"classic_victory".equals(screen)) return;
            completed++;
            long now=SystemClock.elapsedRealtime();
            Activity a=getActivity();
            if(!enabled||a==null||paused||destroyed||showing||!"classic_victory".equals(screen)) return;
            try{
                if(completed>=3 && now-lastInterstitial>=120000 && interstitial!=null && interstitial.isLoaded()){
                    completed=0;lastInterstitial=now;showing=true;updateBanner();interstitial.show(a);
                } else preload();
            } catch(RuntimeException | LinkageError e){showing=false;updateBanner();Log.w(TAG,"Ad skipped",e);}
        });
    }
    @Override public void onMainPause(){runOnUiThread(()->{paused=true;updateBanner();if(banner!=null)banner.pause();});}
    @Override public void onMainResume(){runOnUiThread(()->{paused=false;if(banner!=null)banner.resume();if(wanted){ensureBanner();preload();}});}
    @Override public void onMainDestroy(){runOnUiThread(()->{
        destroyed=true;wanted=false;updateBanner();
        if(banner!=null){if(banner.getParent() instanceof ViewGroup)((ViewGroup)banner.getParent()).removeView(banner);banner.destroy();banner=null;}
        interstitial=null;gameContainer=null;
    });}
}
