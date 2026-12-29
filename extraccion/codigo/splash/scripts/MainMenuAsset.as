package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol140")]
   public dynamic class MainMenuAsset extends MovieClip
   {
      
      public var code_btn:CodeBtnMenu;
      
      public var play_btn:PlayBtnMMenu;
      
      public var continue_btn:ContinueBtnMMenu;
      
      public function MainMenuAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,25,this.frame26,35,this.frame36,41,this.frame42,45,this.frame46);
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
      
      internal function frame3() : *
      {
         dispatchEvent(new Event("PlayFx"));
      }
      
      internal function frame26() : *
      {
         dispatchEvent(new Event("PlayMusic"));
      }
      
      internal function frame36() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame42() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame46() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

