package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol895")]
   public dynamic class TournamentSelectionAsset extends MovieClip
   {
      
      public var tournamentWon:tournamentWonText;
      
      public var boss_mc:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public var base:MovieClip;
      
      public var scrollLeft:ArrowBtn;
      
      public var rewards:MovieClip;
      
      public var playContainer:MovieClip;
      
      public var title:tournamentSelectionTitle;
      
      public var close_btn:CloseBtnPurchase;
      
      public var blurContainer:MovieClip;
      
      public var scrollRight:ArrowBtn;
      
      public var requirements:MovieClip;
      
      public function TournamentSelectionAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,37,this.frame38,39,this.frame40,49,this.frame50);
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
      
      internal function frame38() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame40() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame50() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

