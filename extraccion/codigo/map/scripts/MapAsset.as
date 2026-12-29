package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol344")]
   public dynamic class MapAsset extends MovieClip
   {
      
      public var tournament_btn:tournamentButton;
      
      public var sound_btn:SoundBtn;
      
      public var player_lvl_info:MovieClip;
      
      public var shop_btn:shopButton;
      
      public var player_medals_info:MovieClip;
      
      public var watch:MovieClip;
      
      public var quick_fight_btn:stadiumButton;
      
      public var clickBlocker:MovieClip;
      
      public var player_gold_info:MovieClip;
      
      public var aliens_btn:trainingButton;
      
      public function MapAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,17,this.frame18,59,this.frame60,77,this.frame78,96,this.frame97,127,this.frame128,128,this.frame129,145,this.frame146);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN));
         play();
      }
      
      internal function frame18() : *
      {
         dispatchEvent(new Event("PlayFadeInSnd"));
      }
      
      internal function frame60() : *
      {
         dispatchEvent(new Event("PlayMapMusic"));
      }
      
      internal function frame78() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame97() : *
      {
         stop();
      }
      
      internal function frame128() : *
      {
         stop();
      }
      
      internal function frame129() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame146() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

