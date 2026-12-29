package players.effects
{
   import battle.Battle;
   import players.aliens.Alien;
   
   public class Effect
   {
      
      public static const TARGET_ME:String = "M";
      
      public static const TARGET_ENEMY:String = "E";
      
      public static const SOURCE_ITEM:int = 0;
      
      public static const SOURCE_SKILL:int = 1;
      
      protected var _id:String;
      
      protected var _power:int;
      
      protected var _effectCalculatedPower:int;
      
      protected var _inmediateConsumption:Boolean;
      
      protected var _name:String;
      
      protected var _description:String;
      
      protected var _target:String;
      
      protected var _affectsAt:String;
      
      protected var _isconsumedAt:String;
      
      protected var _chance:int;
      
      protected var _hits:int;
      
      protected var _shown:Boolean;
      
      protected var _affecting:Boolean;
      
      protected var _alienOwner:Alien;
      
      protected var _alienTarget:Alien;
      
      protected var _battle:Battle;
      
      protected var _baseHits:int;
      
      protected var _source:int;
      
      protected var _wiped:Boolean;
      
      protected var _effectData:Object;
      
      protected var _isStateEffect:Boolean;
      
      protected var _isAnnounceable:Boolean;
      
      public function Effect(param1:Object, param2:int)
      {
         super();
         this._id = String(param1.id);
         this._power = int(param1.power);
         this._effectData = param1;
         this._baseHits = 0;
         this._source = param2;
         this._isStateEffect = false;
         this._isAnnounceable = false;
         this._shown = false;
         this._affecting = false;
         this._wiped = false;
         this.InitializeEffect();
      }
      
      public function CheckShow() : Boolean
      {
         if(!this._shown)
         {
            this._shown = true;
            return true;
         }
         return false;
      }
      
      public function CheckAffect(param1:String) : Boolean
      {
         if(!this._affecting)
         {
            if(this._affectsAt == param1 || param1 == Battle.STATE_UPDATE_ITEM_EFFECTS && this._source == SOURCE_ITEM)
            {
               this._affecting = true;
               this.Affect();
               return true;
            }
         }
         return false;
      }
      
      public function CheckConsumption(param1:String) : void
      {
         if(this._affecting)
         {
            if(this._isconsumedAt == param1)
            {
               --this._hits;
               if(this._hits == 0)
               {
                  this._affecting = false;
                  this.Unaffect();
               }
            }
         }
      }
      
      public function SetUp(param1:Battle, param2:Alien, param3:Alien) : void
      {
         this._battle = param1;
         this._alienOwner = param2;
         if(this._target == TARGET_ME)
         {
            this._alienTarget = param2;
         }
         else
         {
            this._alienTarget = param3;
         }
      }
      
      protected function InitializeEffect() : void
      {
         this._name = "Effect " + this._id;
         this._description = "DescriptionEffect " + this._id;
      }
      
      public function DoesEffect() : Boolean
      {
         return true;
      }
      
      public function CalculateEffect() : void
      {
      }
      
      protected function Affect() : void
      {
      }
      
      protected function Unaffect() : void
      {
      }
      
      public function Wipe() : void
      {
         if(this._affecting || this._shown)
         {
            this._wiped = true;
            this.Unaffect();
         }
      }
      
      public function get id() : String
      {
         return this._id;
      }
      
      public function get target() : String
      {
         return this._target;
      }
      
      public function get hits() : int
      {
         return this._hits;
      }
      
      public function get inmediateConsumption() : Boolean
      {
         return this._inmediateConsumption;
      }
      
      public function get effectCalculatedPower() : int
      {
         return this._effectCalculatedPower;
      }
      
      public function get wiped() : Boolean
      {
         return this._wiped;
      }
      
      public function get alienTarget() : Alien
      {
         return this._alienTarget;
      }
      
      public function get isStateEffect() : Boolean
      {
         return this._isStateEffect;
      }
      
      public function get isAnnounceable() : Boolean
      {
         return this._isAnnounceable;
      }
      
      public function Destroy() : void
      {
         this._alienOwner = null;
         this._alienTarget = null;
         this._battle = null;
         this._effectData = null;
      }
   }
}

