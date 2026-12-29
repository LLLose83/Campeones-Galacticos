package ui
{
   import battle.BattleGame;
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import tutorial.TutorialManager;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIGameLost extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      public function UIGameLost(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         RollOutBtn(View.getChildByName("q_retry_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("q_map_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnMapButtonClick);
         RollOutBtn(View.getChildByName("t_map_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnMapButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(View.getChildByName("q_retry_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("q_map_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnMapButtonClick);
         RollOutBtn(View.getChildByName("t_map_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnMapButtonClick);
      }
      
      private function OnPlayButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         MainApp.instance.OnGameEvent("BattleLostPlayClicked");
      }
      
      private function OnMapButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         MainApp.instance.OnGameEvent("GoBackToMapFromBattle");
      }
      
      private function SetUpScreen() : void
      {
         if(GameManager.Instance.battleGame.getGameType() == BattleGame.GAME_QUICK_BATTLE)
         {
            _view.getChildByName("q_retry_btn").visible = true;
            _view.getChildByName("q_map_btn").visible = true;
            _view.getChildByName("t_map_btn").visible = false;
            TextField(MovieClip(_view.getChildByName("description")).getChildByName("gameLostDescription")).text = String(TextLoader.Instance.Texts["gameLostDescriptionQuickBattle"]);
         }
         else
         {
            _view.getChildByName("q_retry_btn").visible = false;
            _view.getChildByName("q_map_btn").visible = false;
            _view.getChildByName("t_map_btn").visible = true;
            TextField(MovieClip(_view.getChildByName("description")).getChildByName("gameLostDescription")).text = String(TextLoader.Instance.Texts["gameLostDescriptionTournament"]);
         }
         if(TutorialManager.Instance.IsActive())
         {
            RollOutBtn(View.getChildByName("q_map_btn")).Disable();
         }
         else
         {
            RollOutBtn(View.getChildByName("q_map_btn")).Enable();
         }
      }
      
      override public function FadeIn() : void
      {
         Sfx.PlayMusic("GameOverFx");
         this.SetUpScreen();
         this.BlurBack(0.2);
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUpScreen();
         this.BlurBack(0);
         super.ShowFadedIn();
      }
      
      override public function Hide() : void
      {
         if(Sfx.IsPlaying("GameOverFx"))
         {
            Sfx.FadeSound("GameOverFx");
         }
         this.RemoveBlur();
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
         if(Sfx.IsPlaying("GameOverFx"))
         {
            Sfx.FadeSound("GameOverFx");
         }
         this.UnBlurBack(0);
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function BlurBack(param1:Number) : void
      {
         this.RemoveBlur();
         this._blurBitmap = ScreenModifier.CaptureBackground();
         MovieClip(_view.getChildByName("blurContainer")).addChild(this._blurBitmap);
         ScreenModifier.BlurBitmap(this._blurBitmap,param1);
         ScreenModifier.BWBitmap(this._blurBitmap,param1);
      }
      
      private function UnBlurBack(param1:Number) : void
      {
         if(this._blurBitmap != null)
         {
            ScreenModifier.UnBlurBitmap(this._blurBitmap,param1,this.RemoveBlur);
            ScreenModifier.UnBWBitmap(this._blurBitmap,param1);
         }
      }
      
      private function RemoveBlur() : void
      {
         if(this._blurBitmap != null)
         {
            if(this._blurBitmap.parent != null)
            {
               this._blurBitmap.parent.removeChild(this._blurBitmap);
            }
            this._blurBitmap = null;
         }
      }
   }
}

