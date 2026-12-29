package ui
{
   import buttons.RollOutBtn;
   import buttons.SoundButton;
   import com.greensock.TweenLite;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import tutorial.TutorialManager;
   
   public class HUDManager
   {
      
      private static var _instance:HUDManager;
      
      private var _view:MovieClip = null;
      
      public function HUDManager(param1:SingletonBlocker)
      {
         super();
         if(param1 == null)
         {
            return;
         }
      }
      
      public static function get Instance() : HUDManager
      {
         if(!(HUDManager._instance is HUDManager))
         {
            HUDManager._instance = new HUDManager(new SingletonBlocker());
         }
         return _instance;
      }
      
      public function get View() : MovieClip
      {
         return this._view;
      }
      
      public function Initialize(param1:MovieClip) : void
      {
         this._view = param1;
         this._view.tabChildren = false;
         RollOutBtn(this.View.getChildByName("exit_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnExitButtonClick);
         Sfx.AddSoundButton(SoundButton(this.View.getChildByName("sound_btn")));
      }
      
      private function OnExitButtonClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("OnExitBtnClick");
      }
      
      public function Update(param1:int) : void
      {
      }
      
      public function Show(param1:Boolean = false) : void
      {
         if(param1)
         {
            this._view.alpha = 1;
         }
         else
         {
            TweenLite.to(this._view,1,{"alpha":1});
         }
         this._view.visible = true;
         this._view.getChildByName("exit_btn").visible = !TutorialManager.Instance.IsActive();
      }
      
      public function Hide(param1:Boolean = false) : void
      {
         if(param1)
         {
            this._view.alpha = 0;
         }
         else
         {
            TweenLite.to(this._view,1,{"alpha":0});
         }
      }
      
      public function OnPause() : void
      {
         Debugger.Log("HUD PAUSE");
         this.View.gotoAndStop("pause");
      }
      
      public function OnResume() : void
      {
         Debugger.Log("HUD RESUME");
         this.View.gotoAndStop("idle");
      }
      
      public function Reset() : void
      {
      }
   }
}

class SingletonBlocker
{
   
   public function SingletonBlocker()
   {
      super();
   }
}
