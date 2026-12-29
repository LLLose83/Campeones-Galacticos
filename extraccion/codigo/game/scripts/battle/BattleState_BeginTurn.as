package battle
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import players.aliens.Alien;
   import view.LayerFactory;
   
   public class BattleState_BeginTurn extends BattleState
   {
      
      private var _alien:Alien;
      
      private var _pause:Boolean;
      
      private var _pauseTime:int;
      
      private var _alienMarker:MovieClip;
      
      private var _animationOver:Boolean;
      
      public function BattleState_BeginTurn(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this._alien = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._alienMarker = _battle.battleHUD.GetAlienMarker(_battle.activePlayerNumber);
         this._alienMarker.visible = true;
         if(_battle.activePlayerNumber == 1)
         {
            _battle.battleHUD.GetAlienMarker(2).visible = false;
         }
         else
         {
            _battle.battleHUD.GetAlienMarker(1).visible = false;
         }
         _battle.ClearItemsUsedList();
         if(_battle.activePlayerNumber == 1)
         {
            this._alienMarker.x = 240;
            this._alienMarker.y = 400;
            LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChildAt(this._alienMarker,0);
         }
         else
         {
            this._alienMarker.x = 240;
            this._alienMarker.y = 400;
            LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChildAt(this._alienMarker,0);
         }
         Sfx.PlaySound("AlienMarkerSnd");
         if(this._alien.currentHp > 0)
         {
            this._alien.SetState(Alien.ST_IDLE);
         }
         _battle.actionsLeft = 1;
         if(_battle.activePlayerNumber == 1)
         {
            this._pause = false;
         }
         else if(this._alien.currentHp > 0)
         {
            this._pause = true;
            this._pauseTime = 1000;
         }
         this._animationOver = false;
         this._alienMarker.gotoAndPlay("in");
         this._alienMarker.addEventListener("wristInOver",this.onWristInOver);
      }
      
      private function onWristInOver(param1:Event) : void
      {
         this._animationOver = true;
         this._alienMarker.removeEventListener("wristInOver",this.onWristInOver);
      }
      
      private function onContinue(param1:KeyboardEvent) : void
      {
         this._pause = false;
         GameContext.GlobalStage.removeEventListener(KeyboardEvent.KEY_UP,this.onContinue);
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         if(this._pause)
         {
            this._pauseTime -= param1;
            if(this._pauseTime <= 0)
            {
               this._pause = false;
            }
         }
         if(!this._pause)
         {
            this.CheckNextState();
         }
      }
      
      private function CheckNextState() : void
      {
         if(this._animationOver)
         {
            if(this._alien.currentHp <= 0)
            {
               _battle.SetState(Battle.STATE_DEFEATED_ALIEN);
            }
            else
            {
               _battle.SetState(Battle.STATE_UPDATE_EFFECTS_1);
            }
         }
      }
      
      override public function Destroy() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = _battle.battleHUD.GetAlienMarker(1);
         _loc1_.removeEventListener("wristInOver",this.onWristInOver);
         _loc1_ = _battle.battleHUD.GetAlienMarker(2);
         _loc1_.removeEventListener("wristInOver",this.onWristInOver);
         this._alienMarker = null;
         _battle = null;
         this._alien = null;
      }
   }
}

